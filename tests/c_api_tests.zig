const std = @import("std");
const testing = std.testing;
const root = @import("zslay");
const c_api = @import("c_api");
const CApiHarness = struct {
    input: []const u8 = &.{},
    input_offset: usize = 0,
    over_report: bool = false,
    over_report_send: bool = false,

    chunk_count: usize = 0,
    chunk_lens: [4]usize = @splat(0),
    chunk_offsets: [4]u64 = @splat(0),
    chunk_totals: [4]u64 = @splat(0),
    chunk_ends: [4]u8 = @splat(0),
    chunk_fins: [4]u8 = @splat(0),
    received: [5000]u8 = @splat(0),
    received_len: usize = 0,

    sent: [8192]u8 = @splat(0),
    sent_len: usize = 0,
    send_limit: usize = 0,
    discard_sent: bool = false,

    conn: ?*anyopaque = null,
    conn_mem: ?*anyopaque = null,
    tx_nodes: ?*anyopaque = null,
    reenter: bool = false,
    reenter_init: bool = false,
    try_queue_chunk: bool = false,
    reentrant_result: c_int = 0,
    reentrant_init: ?*anyopaque = null,
    queued_chunk_result: c_int = 0,
    reply_node: root.FrameNode = .{},
    recv_calls: usize = 0,
    send_calls: usize = 0,
    mask_calls: usize = 0,

    mask_result: c_int = 0,
    mask_key: root.MaskingKey = .{ 1, 2, 3, 4 },

    fn from_user_data(user_data: ?*anyopaque) *CApiHarness {
        return @ptrCast(@alignCast(user_data.?));
    }

    fn recv(buf: [*]u8, len: usize, user_data: ?*anyopaque) callconv(.c) isize {
        const self = from_user_data(user_data);
        self.recv_calls += 1;
        if (self.over_report) return @intCast(len + 1);

        const available = self.input.len - self.input_offset;
        const read_len = @min(len, available);
        if (read_len == 0) return 0;

        @memcpy(buf[0..read_len], self.input[self.input_offset .. self.input_offset + read_len]);
        self.input_offset += read_len;
        return @intCast(read_len);
    }

    fn send(buf: [*]const u8, len: usize, user_data: ?*anyopaque) callconv(.c) isize {
        const self = from_user_data(user_data);
        self.send_calls += 1;
        if (self.over_report_send) return @intCast(len + 1);

        const write_len = if (self.send_limit == 0) len else @min(len, self.send_limit);
        if (self.discard_sent) return @intCast(write_len);
        if (self.sent_len + write_len > self.sent.len) return -1;

        @memcpy(self.sent[self.sent_len .. self.sent_len + write_len], buf[0..write_len]);
        self.sent_len += write_len;
        return @intCast(write_len);
    }

    fn on_frame(
        _: u8,
        fin: u8,
        payload: ?[*]const u8,
        len: usize,
        payload_offset: u64,
        frame_len: u64,
        end_of_frame: u8,
        user_data: ?*anyopaque,
    ) callconv(.c) void {
        const self = from_user_data(user_data);
        const index = self.chunk_count;
        self.chunk_lens[index] = len;
        self.chunk_offsets[index] = payload_offset;
        self.chunk_totals[index] = frame_len;
        self.chunk_ends[index] = end_of_frame;
        self.chunk_fins[index] = fin;
        self.chunk_count += 1;

        if (len != 0) {
            @memcpy(self.received[self.received_len .. self.received_len + len], payload.?[0..len]);
            self.received_len += len;
        }

        if (self.try_queue_chunk and len != 0) {
            self.queued_chunk_result = c_api.zslay_conn_prepare_frame(
                self.conn,
                &self.reply_node,
                1,
                @backingInt(root.Opcode.binary),
                payload,
                len,
                0,
            );
        }
        if (self.reenter) {
            self.reentrant_result = c_api.zslay_conn_recv(self.conn);
        }
        if (self.reenter_init) {
            self.reentrant_init = c_api.zslay_conn_init(
                self.conn_mem,
                self,
                CApiHarness.recv,
                CApiHarness.send,
                CApiHarness.on_frame,
                null,
                self.tx_nodes,
                1,
                @backingInt(root.EndpointRole.server),
                1024,
                1024,
            );
        }
    }

    fn gen_mask(buf: [*]u8, len: usize, user_data: ?*anyopaque) callconv(.c) c_int {
        const self = from_user_data(user_data);
        self.mask_calls += 1;
        if (self.mask_result != 0) return self.mask_result;
        if (len != self.mask_key.len) return -1;

        @memcpy(buf[0..len], &self.mask_key);
        return 0;
    }
};

test "C API: bound empty frame delivery to one frame per call" {
    const wire = [_]u8{
        0x81, 0x80, 1, 2, 3, 4,
        0x81, 0x80, 5, 6, 7, 8,
    };
    var harness = CApiHarness{ .input = &wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(1, harness.chunk_count);
    try testing.expectEqual(12, harness.input_offset);
    try testing.expectEqual(@as(usize, 1), harness.recv_calls);
    try testing.expectEqual(0, harness.chunk_lens[0]);
    try testing.expectEqual(1, harness.chunk_ends[0]);

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(2, harness.chunk_count);
    try testing.expectEqual(12, harness.input_offset);
    try testing.expectEqual(@as(usize, 1), harness.recv_calls);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
}

test "C API: init rejects invalid arguments" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    const role: u8 = @backingInt(root.EndpointRole.server);
    var pending: usize = 0;

    const valid = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        role,
        1024,
        1024,
    );
    try testing.expect(valid != null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        2,
        1024,
        1024,
    ) == null);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(valid.?, &pending));
    try testing.expectEqual(@as(usize, 0), pending);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        null,
        1,
        role,
        1024,
        1024,
    ) == null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &conn_mem[0],
        1,
        role,
        1024,
        1024,
    ) == null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        null,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        role,
        1024,
        1024,
    ) == null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        null,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        role,
        1024,
        1024,
    ) == null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        null,
        null,
        &tx_nodes,
        tx_nodes.len,
        role,
        1024,
        1024,
    ) == null);

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem[1],
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        role,
        1024,
        1024,
    ) == null);
}

test "C API: masked partial sends preserve mask offsets" {
    const payload_len = 5000;
    var payload: [payload_len]u8 = undefined;
    for (&payload, 0..) |*byte, index| byte.* = @truncate(index);

    var harness = CApiHarness{ .send_limit = 1 };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        CApiHarness.gen_mask,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.client),
        payload_len,
        payload_len,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.binary), &payload, payload.len, 1),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));

    var pending: usize = 1;
    var calls: usize = 0;
    while (pending != 0 and calls < 10_000) : (calls += 1) {
        const status = c_api.zslay_conn_send(conn);
        try testing.expect(status == c_api.ResultOk or status == c_api.ResultProgress);
        try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    }

    try testing.expectEqual(@as(usize, 0), pending);
    try testing.expectEqual(node.header_len + payload_len, harness.sent_len);

    const transmitted = harness.sent[node.header_len .. node.header_len + payload_len];
    var unmasked: [payload_len]u8 = undefined;
    @memcpy(&unmasked, transmitted);
    root.mask(&unmasked, harness.mask_key, 0);
    try testing.expectEqualSlices(u8, &payload, &unmasked);
}

test "C API: on_frame payload cannot be queued" {
    const wire = [_]u8{
        0x81,    0x85,    1,       2,       3,       4,
        'h' ^ 1, 'e' ^ 2, 'l' ^ 3, 'l' ^ 4, 'o' ^ 1,
    };
    var harness = CApiHarness{ .input = &wire, .try_queue_chunk = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;
    harness.conn = conn;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(c_api.ResultInvalidArgument, harness.queued_chunk_result);
    try testing.expectEqualSlices(u8, "hello", harness.received[0..harness.received_len]);
}

test "C API: prepare_frame maps close and direction errors" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [2]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    var valid_close = [_]u8{ 0x03, 0xE8 };
    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(
            conn,
            &node,
            1,
            @backingInt(root.Opcode.close),
            &valid_close,
            valid_close.len,
            0,
        ),
    );
    try testing.expectEqual(@as(u8, 0x88), node.header_buf[0]);

    try testing.expectEqual(
        c_api.ResultProtocolError,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.close), "x", 1, 0),
    );

    var bad_utf8_close = [_]u8{ 0x03, 0xE8, 0xff };
    try testing.expectEqual(
        c_api.ResultInvalidUtf8,
        c_api.zslay_conn_prepare_frame(
            conn,
            &node,
            1,
            @backingInt(root.Opcode.close),
            &bad_utf8_close,
            bad_utf8_close.len,
            0,
        ),
    );

    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.text), "x", 1, 1),
    );

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.continuation), "x", 1, 0),
    );
    try testing.expectEqual(c_api.ResultProtocolError, c_api.zslay_conn_queue_frame(conn, &node));
}

test "C API: queued transmit slot rejects node reuse" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [2]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;
    const text = @backingInt(root.Opcode.text);

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &tx_nodes[0], 1, text, null, 0, 0),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &tx_nodes[0]));

    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &tx_nodes[0], 1, text, null, 0, 0),
    );
    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &tx_nodes[1], 1, text, null, 0, 0),
    );
}

test "C API: receive staging coalesces header and payload" {
    const payload_len = 128;
    const key = root.MaskingKey{ 0x11, 0x22, 0x33, 0x44 };
    const header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.binary),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 126,
        .mask = true,
    };

    var wire: [payload_len + 8]u8 = undefined;
    const header_len = try root.encode_header(&wire, header, payload_len, key);
    for (wire[header_len..], 0..) |*byte, index| byte.* = @truncate(index);
    root.mask(wire[header_len..], key, 0);

    var harness = CApiHarness{ .input = &wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        payload_len,
        payload_len,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(@as(usize, 2), harness.recv_calls);
    try testing.expectEqual(@as(usize, payload_len), harness.received_len);
    try testing.expectEqual(@as(usize, 0), harness.chunk_offsets[0]);
    try testing.expectEqual(@as(u64, payload_len), harness.chunk_totals[0]);
    try testing.expectEqual(@as(u8, 1), harness.chunk_ends[0]);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));

    for (harness.received[0..harness.received_len], 0..) |byte, index| {
        try testing.expectEqual(@as(u8, @truncate(index)), byte);
    }
}

test "C API: receive-only connection accepts null transmit storage" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        null,
        0,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_send(conn));
    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, 1, "hi".ptr, 2, 0),
    );
    try testing.expectEqual(c_api.ResultQueueFull, c_api.zslay_conn_queue_frame(conn, &node));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_reset_tx(conn));
}

test "C API: reentrant init is rejected" {
    const wire = [_]u8{ 0x81, 0x80, 1, 2, 3, 4 };
    var harness = CApiHarness{ .input = &wire, .reenter_init = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var pending: usize = 0;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;
    harness.conn = conn;
    harness.conn_mem = &conn_mem;
    harness.tx_nodes = &tx_nodes;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(null, harness.reentrant_init);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
}

test "C API: reentrant receive is rejected" {
    const wire = [_]u8{ 0x81, 0x80, 1, 2, 3, 4 };
    var harness = CApiHarness{ .input = &wire, .reenter = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;
    harness.conn = conn;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(c_api.ResultReentrant, harness.reentrant_result);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
}

test "C API: reject callback over-reporting" {
    var harness = CApiHarness{ .over_report = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    try testing.expectEqual(c_api.ResultCallbackError, c_api.zslay_conn_recv(conn_opt.?));
}

test "C API: reject invalid close before invoking the mask generator" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node = root.FrameNode{ .header_len = 123 };

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        CApiHarness.gen_mask,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.client),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);

    try testing.expectEqual(
        c_api.ResultProtocolError,
        c_api.zslay_conn_prepare_frame(
            conn_opt.?,
            &node,
            1,
            @backingInt(root.Opcode.close),
            "x",
            1,
            1,
        ),
    );
    try testing.expectEqual(@as(usize, 0), harness.mask_calls);
    try testing.expectEqual(@as(usize, 123), node.header_len);
}

test "C API: reject out-of-range scalars" {
    const payload = "x";
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;
    const text = @backingInt(root.Opcode.text);

    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &node, 2, text, payload.ptr, payload.len, 0),
    );
    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, text, payload.ptr, payload.len, 2),
    );
    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, 0x3, payload.ptr, payload.len, 0),
    );
    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, text, null, payload.len, 0),
    );
}

test "C API: reject send callback over-reporting" {
    const payload = "x";
    var harness = CApiHarness{ .over_report_send = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, 2, payload.ptr, payload.len, 0),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));
    try testing.expectEqual(c_api.ResultCallbackError, c_api.zslay_conn_send(conn));
    try testing.expectEqual(0, tx_nodes[0].header_sent);
}

test "C API: require a successful client mask generator" {
    const payload = "x";
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node = root.FrameNode{ .header_len = 123 };

    try testing.expect(c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.client),
        1024,
        1024,
    ) == null);

    harness.mask_result = -1;
    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        CApiHarness.gen_mask,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.client),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    try testing.expectEqual(
        c_api.ResultCallbackError,
        c_api.zslay_conn_prepare_frame(conn_opt.?, &node, 1, 1, payload.ptr, payload.len, 1),
    );
    try testing.expectEqual(123, node.header_len);

    harness.mask_result = 0;
    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn_opt.?, &node, 1, 1, payload.ptr, payload.len, 1),
    );
    try testing.expectEqualSlices(
        u8,
        &harness.mask_key,
        node.header_buf[node.header_len - harness.mask_key.len .. node.header_len],
    );
}

test "C API: reset abandons receive state" {
    const wire = [_]u8{
        0x01,    0x80,    1, 2, 3, 4,
        0x81,    0x82,    1, 2, 3, 4,
        'h' ^ 1, 'i' ^ 2,
    };
    var harness = CApiHarness{ .input = &wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(1, harness.chunk_count);
    try testing.expectEqual(0, harness.chunk_fins[0]);
    try testing.expectEqual(0, harness.received_len);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_reset(conn));
    try testing.expectEqual(c_api.ResultInvalidArgument, c_api.zslay_conn_reset(null));

    const second_wire = [_]u8{ 0x81, 0x82, 1, 2, 3, 4, 'y' ^ 1, 'o' ^ 2 };
    harness.input = &second_wire;
    harness.input_offset = 0;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(2, harness.chunk_count);
    try testing.expectEqual(2, harness.chunk_lens[1]);
    try testing.expectEqual(1, harness.chunk_fins[1]);
    try testing.expectEqual(1, harness.chunk_ends[1]);
    try testing.expectEqualSlices(u8, "yo", harness.received[0..harness.received_len]);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(2, harness.chunk_count);
}

test "C API: reset recovers after a protocol error" {
    const invalid_wire = [_]u8{ 0x81, 0x00 };
    const valid_wire = [_]u8{ 0x81, 0x80, 1, 2, 3, 4 };
    var harness = CApiHarness{ .input = &invalid_wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProtocolError, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_reset(conn));

    harness.input = &valid_wire;
    harness.input_offset = 0;
    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
}

test "C API: send budget reports progress" {
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [100]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;
    var pending: usize = 0;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    for (0..tx_nodes.len) |_| {
        try testing.expectEqual(
            c_api.ResultOk,
            c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.text), null, 0, 0),
        );
        try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));
    }

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_send(conn));
    try testing.expectEqual(@as(usize, 64), harness.send_calls);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expect(pending != 0);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_send(conn));
    try testing.expectEqual(@as(usize, 100), harness.send_calls);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 0), pending);
}

test "C API: send byte budget bounds large unmasked frames" {
    const payload_len = 300_000;
    var payload: [payload_len]u8 = @splat(0x5a);
    var harness = CApiHarness{ .discard_sent = true };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;
    var pending: usize = 1;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        payload_len,
        payload_len,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.binary), &payload, payload.len, 0),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_send(conn));
    try testing.expectEqual(@as(usize, 5), harness.send_calls);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 1), pending);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_send(conn));
    try testing.expectEqual(@as(usize, 6), harness.send_calls);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 0), pending);
}

test "C API: send masked client payload" {
    const payload = "hello";
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        CApiHarness.gen_mask,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.client),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, @backingInt(root.Opcode.text), payload.ptr, payload.len, 1),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_send(conn));

    try testing.expectEqual(node.header_len + payload.len, harness.sent_len);
    try testing.expectEqual(@as(u8, 0x81), harness.sent[0]);
    try testing.expect(harness.sent[1] & 0x80 != 0);

    const transmitted = harness.sent[node.header_len..harness.sent_len];
    var expected: [payload.len]u8 = undefined;
    for (payload, 0..) |byte, index| {
        expected[index] = byte ^ harness.mask_key[index % harness.mask_key.len];
    }
    try testing.expectEqualSlices(u8, &expected, transmitted);

    var unmasked: [payload.len]u8 = undefined;
    @memcpy(&unmasked, transmitted);
    root.mask(&unmasked, harness.mask_key, 0);
    try testing.expectEqualSlices(u8, payload, &unmasked);
}

test "C API: stream chunks with explicit frame completion" {
    const payload_len = 5000;
    const key = root.MaskingKey{ 0x11, 0x22, 0x33, 0x44 };
    const header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.binary),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 126,
        .mask = true,
    };

    var wire: [payload_len + 8]u8 = undefined;
    const header_len = try root.encode_header(&wire, header, payload_len, key);
    for (wire[header_len..], 0..) |*byte, index| byte.* = @truncate(index);
    root.mask(wire[header_len..], key, 0);

    var harness = CApiHarness{ .input = &wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    try testing.expect(c_api.zslay_conn_get_size() <= conn_mem.len);
    try testing.expect(c_api.zslay_conn_get_align() <= 64);
    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        payload_len,
        payload_len,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(1, harness.chunk_count);
    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(2, harness.chunk_count);
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));

    try testing.expectEqual(4096, harness.chunk_lens[0]);
    try testing.expectEqual(payload_len - 4096, harness.chunk_lens[1]);
    try testing.expectEqual(0, harness.chunk_offsets[0]);
    try testing.expectEqual(4096, harness.chunk_offsets[1]);
    try testing.expectEqual(payload_len, harness.chunk_totals[0]);
    try testing.expectEqual(payload_len, harness.chunk_totals[1]);
    try testing.expectEqual(0, harness.chunk_ends[0]);
    try testing.expectEqual(1, harness.chunk_ends[1]);
    try testing.expectEqual(payload_len, harness.received_len);

    for (harness.received[0..harness.received_len], 0..) |byte, index| {
        try testing.expectEqual(@as(u8, @truncate(index)), byte);
    }
}

test "C API: stream fragmented frames across receive calls" {
    const wire = [_]u8{
        0x01, 0x83, 1, 2, 3, 4, 'a' ^ 1, 'b' ^ 2, 'c' ^ 3,
        0x80, 0x82, 1, 2, 3, 4, 'd' ^ 1, 'e' ^ 2,
    };
    var harness = CApiHarness{ .input = &wire };
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [1]root.FrameNode = undefined;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 1), harness.chunk_count);
    try testing.expectEqual(@as(usize, 3), harness.chunk_lens[0]);
    try testing.expectEqual(@as(u64, 3), harness.chunk_totals[0]);
    try testing.expectEqual(@as(u8, 0), harness.chunk_fins[0]);
    try testing.expectEqual(@as(u8, 1), harness.chunk_ends[0]);

    try testing.expectEqual(c_api.ResultProgress, c_api.zslay_conn_recv(conn));
    try testing.expectEqual(@as(usize, 2), harness.chunk_count);
    try testing.expectEqual(@as(usize, 2), harness.chunk_lens[1]);
    try testing.expectEqual(@as(u64, 2), harness.chunk_totals[1]);
    try testing.expectEqual(@as(u8, 1), harness.chunk_fins[1]);
    try testing.expectEqual(@as(u8, 1), harness.chunk_ends[1]);
    try testing.expectEqualSlices(u8, "abcde", harness.received[0..harness.received_len]);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_recv(conn));
}

test "C API: tx_pending, reset_tx, and deinit invalidate the handle" {
    const payload = "hi";
    var harness = CApiHarness{};
    var conn_mem: [8192]u8 align(64) = undefined;
    var tx_nodes: [2]root.FrameNode = undefined;
    var node: root.FrameNode = undefined;
    var pending: usize = 0;

    const conn_opt = c_api.zslay_conn_init(
        &conn_mem,
        &harness,
        CApiHarness.recv,
        CApiHarness.send,
        CApiHarness.on_frame,
        null,
        &tx_nodes,
        tx_nodes.len,
        @backingInt(root.EndpointRole.server),
        1024,
        1024,
    );
    try testing.expect(conn_opt != null);
    const conn = conn_opt.?;

    try testing.expectEqual(@as(u32, 2), c_api.AbiVersion);
    try testing.expectEqual(c_api.AbiVersion, c_api.zslay_abi_version());
    try testing.expectEqual(@as(usize, 56), c_api.zslay_frame_node_get_size());
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 0), pending);

    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_conn_prepare_frame(conn, &node, 1, 1, payload.ptr, payload.len, 0),
    );
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_queue_frame(conn, &node));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 1), pending);

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_reset_tx(conn));
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_tx_pending(conn, &pending));
    try testing.expectEqual(@as(usize, 0), pending);
    try testing.expectEqual(c_api.ResultInvalidArgument, c_api.zslay_conn_tx_pending(conn, null));

    try testing.expectEqual(c_api.ResultOk, c_api.zslay_conn_deinit(conn));
    try testing.expectEqual(c_api.ResultInvalidArgument, c_api.zslay_conn_deinit(conn));
    try testing.expectEqual(c_api.ResultInvalidArgument, c_api.zslay_conn_reset(conn));
    try testing.expectEqual(c_api.ResultInvalidArgument, c_api.zslay_conn_tx_pending(conn, &pending));
}

test "C API: validate close payload export" {
    try testing.expectEqual(c_api.ResultOk, c_api.zslay_validate_close_payload(null, 0));

    var one_byte = [_]u8{0x03};
    try testing.expectEqual(
        c_api.ResultProtocolError,
        c_api.zslay_validate_close_payload(&one_byte, one_byte.len),
    );
    try testing.expectEqual(
        c_api.ResultInvalidArgument,
        c_api.zslay_validate_close_payload(null, one_byte.len),
    );

    var valid = [_]u8{ 0x03, 0xE8, 'o', 'k' };
    try testing.expectEqual(
        c_api.ResultOk,
        c_api.zslay_validate_close_payload(&valid, valid.len),
    );

    var bad_utf8 = [_]u8{ 0x03, 0xE8, 0xff };
    try testing.expectEqual(
        c_api.ResultInvalidUtf8,
        c_api.zslay_validate_close_payload(&bad_utf8, bad_utf8.len),
    );
}
