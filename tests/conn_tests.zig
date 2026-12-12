const std = @import("std");
const testing = std.testing;
const root = @import("zslay");
const support = @import("support.zig");
const init_conn = support.init_conn;
const init_conn_with_rsv1 = support.init_conn_with_rsv1;
const load_header = support.load_header;

test "Connection: stream extended headers before payload" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 1024, 1024);

    try testing.expectEqual(root.RxAction.need_header, try load_header(&conn, &[_]u8{ 0x81, 0x7e }));
    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x00, 0x80 }));
}

test "Connection: enforce endpoint masking direction" {
    var server_nodes: [1]root.FrameNode = undefined;
    var server = try init_conn(&server_nodes, .server, 1024, 1024);
    try testing.expectError(error.PayloadNotMasked, load_header(&server, &[_]u8{ 0x81, 0x00 }));

    server = try init_conn(&server_nodes, .server, 1024, 1024);
    const masked_empty = [_]u8{ 0x81, 0x80, 1, 2, 3, 4 };
    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&server, &masked_empty));
    try server.complete_frame();

    var client_nodes: [1]root.FrameNode = undefined;
    var client = try init_conn(&client_nodes, .client, 1024, 1024);
    try testing.expectError(error.PayloadMasked, load_header(&client, &masked_empty));

    client = try init_conn(&client_nodes, .client, 1024, 1024);
    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&client, &[_]u8{ 0x81, 0x00 }));
}

test "Connection: enforce frame and fragmented message limits" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 10, 10);

    try testing.expectError(error.PayloadTooLarge, load_header(&conn, &[_]u8{ 0x81, 11 }));

    conn = try init_conn(&nodes, .client, 10, 10);
    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x01, 6 }));
    try conn.advance_payload_read(6);
    try conn.complete_frame();

    try testing.expectError(error.PayloadTooLarge, load_header(&conn, &[_]u8{ 0x80, 5 }));
}

test "Connection: validate fragmented frame ordering" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 1024, 1024);

    try testing.expectError(error.ProtocolError, load_header(&conn, &[_]u8{ 0x80, 0x00 }));

    conn = try init_conn(&nodes, .client, 1024, 1024);
    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x01, 0x00 }));
    try conn.complete_frame();

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x89, 0x00 }));
    try conn.complete_frame();
    try testing.expect(conn.rx_fragment.opcode != null);

    var invalid_nodes: [1]root.FrameNode = undefined;
    var invalid = try init_conn(&invalid_nodes, .client, 1024, 1024);
    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&invalid, &[_]u8{ 0x01, 0x00 }));
    try invalid.complete_frame();
    try testing.expectError(error.ProtocolError, load_header(&invalid, &[_]u8{ 0x82, 0x00 }));

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x00, 0x00 }));
    try conn.complete_frame();
    try testing.expect(conn.rx_fragment.opcode != null);

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x80, 0x00 }));
    try conn.complete_frame();
    try testing.expectEqual(null, conn.rx_fragment.opcode);
}

test "Connection: fail closed for masking keys and outbound direction" {
    const payload = "hello";
    const key = root.MaskingKey{ 1, 2, 3, 4 };

    var client_nodes: [1]root.FrameNode = undefined;
    const client = try init_conn(&client_nodes, .client, 5, 5);
    try testing.expectError(
        error.MaskingKeyRequired,
        client.prepare_frame(true, .text, payload, true, null),
    );
    try testing.expectError(
        error.PayloadNotMasked,
        client.prepare_frame(true, .text, payload, false, null),
    );
    _ = try client.prepare_frame(true, .text, payload, true, key);

    var server_nodes: [1]root.FrameNode = undefined;
    const server = try init_conn(&server_nodes, .server, 5, 5);
    try testing.expectError(
        error.PayloadMasked,
        server.prepare_frame(true, .text, payload, true, key),
    );
    try testing.expectError(
        error.ProtocolError,
        server.prepare_frame(true, .text, payload, false, key),
    );
    _ = try server.prepare_frame(true, .text, payload, false, null);
    try testing.expectError(
        error.PayloadTooLarge,
        server.prepare_frame(true, .text, "longer", false, null),
    );
}

test "Connection: validate_outgoing_frame keeps the payload-length signature" {
    var nodes: [1]root.FrameNode = undefined;
    const conn = try init_conn(&nodes, .server, 1024, 1024);

    try conn.validate_outgoing_frame(true, .text, 5, false);
    try testing.expectError(error.PayloadTooLarge, conn.validate_outgoing_frame(true, .text, 1025, false));
    try testing.expectError(error.PayloadMasked, conn.validate_outgoing_frame(true, .text, 5, true));
    try testing.expectError(
        error.ProtocolError,
        conn.validate_outgoing_frame_payload(true, .close, &[_]u8{0x03}, false),
    );
}

test "Connection: reject invalid close payloads on prepare and queue" {
    var nodes: [2]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    try testing.expectError(error.ProtocolError, conn.prepare_frame(true, .close, &[_]u8{0x03}, false, null));

    var invalid_code = [_]u8{ 0x03, 0xEC };
    try testing.expectError(error.ProtocolError, conn.prepare_frame(true, .close, &invalid_code, false, null));

    var invalid_utf8 = [_]u8{ 0x03, 0xE8, 0xff };
    try testing.expectError(error.InvalidUtf8, conn.prepare_frame(true, .close, &invalid_utf8, false, null));

    var payload = [_]u8{ 0x03, 0xE8, 'o', 'k' };
    const node = try conn.prepare_frame(true, .close, &payload, false, null);
    payload[2] = 0xff;
    try testing.expectError(error.InvalidUtf8, conn.queue_frame(node));
    try testing.expectEqual(@as(usize, 0), conn.tx_pending());
}

test "Connection: empty transmit queue is safe" {
    var no_nodes: [0]root.FrameNode = .{};
    var conn = try init_conn(&no_nodes, .server, 1024, 1024);
    try testing.expectEqual(null, conn.advance_tx());
}

test "Connection: empty transmit queue accessors are safe" {
    var no_nodes: [0]root.FrameNode = .{};
    var conn = try init_conn(&no_nodes, .server, 1024, 1024);

    try testing.expectEqual(@as(usize, 0), conn.get_tx_header_buffer().len);
    try testing.expectError(error.InvalidLength, conn.advance_tx_header(0));
    try testing.expectError(error.InvalidLength, conn.advance_tx_header(1));
}

test "Connection: zero-byte advances are rejected" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 1024, 1024);

    try testing.expectError(error.InvalidLength, conn.advance_header_read(0));

    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x81, 0x05 }));
    try testing.expectError(error.InvalidLength, conn.advance_payload_read(0));
    try testing.expectError(error.InvalidLength, conn.advance_payload_read(6));

    var tx_nodes: [1]root.FrameNode = undefined;
    var tx_conn = try init_conn(&tx_nodes, .server, 1024, 1024);
    const node = try tx_conn.prepare_frame(true, .text, "hello", false, null);
    try tx_conn.queue_frame(node);
    try testing.expectError(error.InvalidLength, tx_conn.advance_tx_header(0));
}

test "Connection: complete_frame rejects partial payload and reset recovers" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 1024, 1024);

    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x81, 0x05 }));
    try conn.advance_payload_read(2);
    try testing.expectError(error.ProtocolError, conn.complete_frame());
    try testing.expect(!conn.is_at_frame_boundary());

    conn.reset_rx();
    try testing.expect(conn.is_at_frame_boundary());
    try testing.expectError(error.ProtocolError, load_header(&conn, &[_]u8{ 0x80, 0x00 }));
}

test "Connection: transmit accessors expose payload progress and masking" {
    var server_nodes: [1]root.FrameNode = undefined;
    var server = try init_conn(&server_nodes, .server, 1024, 1024);
    const unmasked = try server.prepare_frame(true, .text, "hello", false, null);
    try server.queue_frame(unmasked);

    try testing.expectEqual(@as(usize, 1), server.tx_pending());
    const header = server.get_tx_header_buffer();
    try server.advance_tx_header(header.len);
    try testing.expectEqual(root.TxAction.write_payload, server.advance_tx().?);
    try testing.expectEqualSlices(u8, "hello", try server.get_tx_payload());
    try testing.expectEqual(@as(usize, 0), try server.get_tx_payload_offset());
    try testing.expectEqual(null, try server.get_tx_masking_key());

    try server.advance_tx_payload(2);
    try testing.expectEqualSlices(u8, "llo", try server.get_tx_payload());
    try testing.expectEqual(@as(usize, 2), try server.get_tx_payload_offset());
    try server.advance_tx_payload(3);
    try testing.expectEqual(null, server.advance_tx());
    try testing.expectEqual(@as(usize, 0), server.tx_pending());

    var client_nodes: [1]root.FrameNode = undefined;
    var client = try init_conn(&client_nodes, .client, 1024, 1024);
    const key = root.MaskingKey{ 9, 8, 7, 6 };
    const masked = try client.prepare_frame(true, .binary, "abc", true, key);
    try client.queue_frame(masked);
    try testing.expectEqual(key, (try client.get_tx_masking_key()).?);
}

test "Connection: accessors expose RX progress and TX overlap" {
    var tx_nodes: [2]root.FrameNode = undefined;
    var conn = try init_conn(&tx_nodes, .server, 1024, 1024);

    const header = [_]u8{ 0x81, 0x83, 1, 2, 3, 4 };
    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &header));
    const decoded = try conn.current_frame();
    try testing.expectEqual(@as(u64, 3), decoded.payload_len);
    try testing.expectEqual(@as(u64, 3), try conn.rx_remaining());

    try conn.advance_payload_read(1);
    try testing.expectEqual(@as(u64, 2), try conn.rx_remaining());

    try testing.expect(!conn.tx_pending_overlaps(@intFromPtr(&tx_nodes[0]), @sizeOf(root.FrameNode)));
    try testing.expect(conn.tx_storage_overlaps(@intFromPtr(&tx_nodes[0]), @sizeOf(root.FrameNode)));

    const node = try conn.prepare_frame(true, .text, "x", false, null);
    try conn.queue_frame(node);
    try testing.expect(conn.tx_pending_overlaps(@intFromPtr(&tx_nodes[0]), @sizeOf(root.FrameNode)));
    try testing.expect(!conn.tx_pending_overlaps(@intFromPtr(&tx_nodes[1]), @sizeOf(root.FrameNode)));

    tx_nodes[0].header_sent = tx_nodes[0].header_len;
    tx_nodes[0].payload_sent = tx_nodes[0].payload.len;
    try testing.expectEqual(null, conn.advance_tx());
    try testing.expect(!conn.tx_pending_overlaps(@intFromPtr(&tx_nodes[0]), @sizeOf(root.FrameNode)));
    try testing.expect(conn.tx_storage_overlaps(@intFromPtr(&tx_nodes[0]), @sizeOf(root.FrameNode)));

    conn.reset_rx();
    try testing.expectError(error.ProtocolError, conn.current_frame());
    try testing.expectError(error.ProtocolError, conn.rx_remaining());
}

test "Connection: reset_tx clears queued frames and fragment state" {
    var nodes: [4]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    const start = try conn.prepare_frame(false, .text, "hello", false, null);
    try conn.queue_frame(start);
    try testing.expect(conn.tx_fragment.opcode != null);

    conn.reset_tx();
    try testing.expectEqual(@as(usize, 0), conn.tx_pending());
    try testing.expectEqual(null, conn.tx_fragment.opcode);
    try testing.expectEqual(null, conn.advance_tx());

    const next = try conn.prepare_frame(true, .text, "world", false, null);
    try conn.queue_frame(next);
    try testing.expectEqual(@as(usize, 1), conn.tx_pending());
}

test "Connection: queued transmit header stays valid" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    const node = try conn.prepare_frame(true, .text, "hello", false, null);
    try conn.queue_frame(node);

    const header = conn.get_tx_header_buffer();
    try testing.expectEqual(@as(usize, 2), header.len);
    try testing.expectEqual(@as(u8, 0x81), header[0]);
    try testing.expectEqual(@intFromPtr(&nodes[0].header_buf), @intFromPtr(header.ptr));

    var copied: root.FrameHeaderBuffer = undefined;
    @memcpy(copied[0..header.len], header);
    try testing.expectEqual(@as(u8, 0x81), copied[0]);
    try testing.expectEqualSlices(u8, node.header_buf[0..node.header_len], copied[0..header.len]);
}

test "Connection: revalidate prepared nodes at the destination queue" {
    var source_nodes: [1]root.FrameNode = undefined;
    const source = try init_conn(&source_nodes, .server, 1024, 1024);
    const unmasked = try source.prepare_frame(true, .binary, "payload", false, null);

    var client_nodes: [2]root.FrameNode = undefined;
    var client = try init_conn(&client_nodes, .client, 1024, 1024);
    try testing.expectError(error.PayloadNotMasked, client.queue_frame(unmasked));

    var limited_nodes: [2]root.FrameNode = undefined;
    var limited = try init_conn(&limited_nodes, .server, 3, 3);
    try testing.expectError(error.PayloadTooLarge, limited.queue_frame(unmasked));
}

test "Connection: validate outbound fragmented frame ordering" {
    var nodes: [8]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 10, 10);

    const orphan = try conn.prepare_frame(true, .continuation, "", false, null);
    try testing.expectError(error.ProtocolError, conn.queue_frame(orphan));

    const start = try conn.prepare_frame(false, .text, "123456", false, null);
    try conn.queue_frame(start);
    try testing.expect(conn.tx_fragment.opcode != null);

    const ping = try conn.prepare_frame(true, .ping, "", false, null);
    try conn.queue_frame(ping);
    try testing.expect(conn.tx_fragment.opcode != null);

    const overlapping = try conn.prepare_frame(true, .binary, "", false, null);
    try testing.expectError(error.ProtocolError, conn.queue_frame(overlapping));

    const oversized = try conn.prepare_frame(true, .continuation, "12345", false, null);
    try testing.expectError(error.PayloadTooLarge, conn.queue_frame(oversized));

    const finish = try conn.prepare_frame(true, .continuation, "1234", false, null);
    try conn.queue_frame(finish);
    try testing.expectEqual(null, conn.tx_fragment.opcode);

    const next = try conn.prepare_frame(true, .binary, "", false, null);
    try conn.queue_frame(next);
}

test "Connection: negotiated rsv1 accepts unfragmented first data frames" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .client, 1024, 1024, true);

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0xc1, 0x00 }));
    try conn.complete_frame();

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0xc2, 0x00 }));
    try conn.complete_frame();
}

test "Connection: negotiated rsv1 accepts a fragmented first data frame" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .client, 1024, 1024, true);

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x41, 0x00 }));
    try conn.complete_frame();
    try testing.expect(conn.rx_fragment.opcode != null);

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x80, 0x00 }));
    try conn.complete_frame();
    try testing.expectEqual(null, conn.rx_fragment.opcode);
}

test "Connection: negotiated rsv1 rejects continuation and control frames" {
    var fragmented_nodes: [1]root.FrameNode = undefined;
    var fragmented = try init_conn_with_rsv1(&fragmented_nodes, .client, 1024, 1024, true);
    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&fragmented, &[_]u8{ 0x01, 0x00 }));
    try fragmented.complete_frame();
    try testing.expectError(error.ProtocolError, load_header(&fragmented, &[_]u8{ 0xc0, 0x00 }));

    var ping_nodes: [1]root.FrameNode = undefined;
    var ping = try init_conn_with_rsv1(&ping_nodes, .client, 1024, 1024, true);
    try testing.expectError(error.ProtocolError, load_header(&ping, &[_]u8{ 0xc9, 0x00 }));

    var close_nodes: [1]root.FrameNode = undefined;
    var close = try init_conn_with_rsv1(&close_nodes, .client, 1024, 1024, true);
    try testing.expectError(error.ProtocolError, load_header(&close, &[_]u8{ 0xc8, 0x00 }));
}

test "Connection: negotiated rsv1 rejects a new data frame mid-fragment" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .client, 1024, 1024, true);

    try testing.expectEqual(root.RxAction.emit_frame, try load_header(&conn, &[_]u8{ 0x01, 0x00 }));
    try conn.complete_frame();
    try testing.expectError(error.ProtocolError, load_header(&conn, &[_]u8{ 0xc1, 0x00 }));
}

test "Connection: default rsv1 rejection remains strict" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 1024, 1024);

    try testing.expectError(error.ProtocolError, load_header(&conn, &[_]u8{ 0xc1, 0x00 }));
    try testing.expectEqual(@as(u64, 0), conn.payload_bytes_processed);

    var rsv2_nodes: [1]root.FrameNode = undefined;
    var rsv2 = try init_conn(&rsv2_nodes, .client, 1024, 1024);
    try testing.expectError(error.ProtocolError, load_header(&rsv2, &[_]u8{ 0xa1, 0x00 }));

    var rsv3_nodes: [1]root.FrameNode = undefined;
    var rsv3 = try init_conn(&rsv3_nodes, .client, 1024, 1024);
    try testing.expectError(error.ProtocolError, load_header(&rsv3, &[_]u8{ 0x91, 0x00 }));
}

test "Connection: rsv1 frame limits still apply" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .client, 0, 1024, true);

    try testing.expectError(error.PayloadTooLarge, load_header(&conn, &[_]u8{ 0xc1, 0x01 }));
}

test "Connection: negotiated rsv1 prepares a first data frame" {
    var nodes: [2]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .server, 1024, 1024, true);

    const text = try conn.prepare_frame_with_options(true, .text, "", false, null, .{ .rsv1 = true });
    try testing.expect(text.rsv1());
    try testing.expectEqual(@as(u8, 0xc1), text.header_buf[0]);
    try conn.queue_frame(text);

    const binary = try conn.prepare_frame_with_options(true, .binary, "", false, null, .{ .rsv1 = true });
    try testing.expect(binary.rsv1());
    try testing.expectEqual(@as(u8, 0xc2), binary.header_buf[0]);
    try conn.queue_frame(binary);
}

test "Connection: negotiated rsv1 rejects continuation and control preparation" {
    var nodes: [1]root.FrameNode = undefined;
    const conn = try init_conn_with_rsv1(&nodes, .server, 1024, 1024, true);

    try testing.expectError(
        error.ProtocolError,
        conn.prepare_frame_with_options(true, .continuation, "", false, null, .{ .rsv1 = true }),
    );
    try testing.expectError(
        error.ProtocolError,
        conn.prepare_frame_with_options(true, .ping, "", false, null, .{ .rsv1 = true }),
    );
    try testing.expectError(
        error.ProtocolError,
        conn.prepare_frame_with_options(true, .close, "", false, null, .{ .rsv1 = true }),
    );

    var strict_nodes: [1]root.FrameNode = undefined;
    const strict = try init_conn(&strict_nodes, .server, 1024, 1024);
    try testing.expectError(
        error.ProtocolError,
        strict.prepare_frame_with_options(true, .text, "", false, null, .{ .rsv1 = true }),
    );
}

test "Connection: negotiated rsv1 rejects a second data frame mid-fragment" {
    var nodes: [3]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .server, 1024, 1024, true);

    const start = try conn.prepare_frame_with_options(false, .text, "a", false, null, .{ .rsv1 = true });
    try conn.queue_frame(start);
    try testing.expect(conn.tx_fragment.opcode != null);

    try testing.expectError(
        error.ProtocolError,
        conn.prepare_frame_with_options(true, .binary, "b", false, null, .{ .rsv1 = true }),
    );

    const finish = try conn.prepare_frame(true, .continuation, "b", false, null);
    try conn.queue_frame(finish);
    try testing.expectEqual(null, conn.tx_fragment.opcode);
}

test "Connection: queue revalidates negotiated rsv1" {
    var source_nodes: [1]root.FrameNode = undefined;
    const source = try init_conn_with_rsv1(&source_nodes, .server, 1024, 1024, true);
    const node = try source.prepare_frame_with_options(true, .text, "", false, null, .{ .rsv1 = true });

    var strict_nodes: [1]root.FrameNode = undefined;
    var strict = try init_conn(&strict_nodes, .server, 1024, 1024);
    try testing.expectError(error.ProtocolError, strict.queue_frame(node));

    var allowing_nodes: [1]root.FrameNode = undefined;
    var allowing = try init_conn_with_rsv1(&allowing_nodes, .server, 1024, 1024, true);
    try allowing.queue_frame(node);
}

test "Connection: reset_tx clears negotiated rsv1 state" {
    var nodes: [2]root.FrameNode = undefined;
    var conn = try init_conn_with_rsv1(&nodes, .server, 1024, 1024, true);

    const start = try conn.prepare_frame_with_options(false, .text, "a", false, null, .{ .rsv1 = true });
    try conn.queue_frame(start);
    conn.reset_tx();

    const fresh = try conn.prepare_frame_with_options(true, .binary, "b", false, null, .{ .rsv1 = true });
    try conn.queue_frame(fresh);
}

test "Connection: validate_outgoing_frame_with_options keeps limits and shape" {
    var nodes: [1]root.FrameNode = undefined;
    const conn = try init_conn_with_rsv1(&nodes, .server, 1024, 1024, true);

    try conn.validate_outgoing_frame_with_options(true, .text, 0, false, .{ .rsv1 = true });
    try conn.validate_outgoing_frame_with_options(true, .binary, 0, false, .{ .rsv1 = true });
    try testing.expectError(
        error.ProtocolError,
        conn.validate_outgoing_frame_with_options(true, .continuation, 0, false, .{ .rsv1 = true }),
    );
    try testing.expectError(
        error.ProtocolError,
        conn.validate_outgoing_frame_with_options(true, .ping, 0, false, .{ .rsv1 = true }),
    );

    var strict_nodes: [1]root.FrameNode = undefined;
    const strict = try init_conn(&strict_nodes, .server, 1024, 1024);
    try testing.expectError(
        error.ProtocolError,
        strict.validate_outgoing_frame_with_options(true, .text, 0, false, .{ .rsv1 = true }),
    );
}

test "Connection: ping preempts an unsent data frame" {
    var nodes: [4]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    const data = try conn.prepare_frame(true, .binary, "data", false, null);
    try conn.queue_frame(data);
    const ping = try conn.prepare_frame(true, .ping, "", false, null);
    try conn.queue_frame(ping);

    try testing.expectEqual(@as(usize, 2), conn.tx_pending());
    const head = &conn.tx_queue.buffer[conn.tx_queue.head];
    try testing.expectEqual(@as(u8, 0x89), head.header_buf[0]);

    try conn.advance_tx_header(head.header_len);
    try testing.expectEqual(root.TxAction.write_header, conn.advance_tx().?);
    const next = &conn.tx_queue.buffer[conn.tx_queue.head];
    try testing.expectEqual(@as(u8, 0x82), next.header_buf[0]);
}

test "Connection: ping does not preempt a partially sent head" {
    var nodes: [4]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    const data = try conn.prepare_frame(true, .binary, "data", false, null);
    try conn.queue_frame(data);
    try conn.advance_tx_header(1);

    const ping = try conn.prepare_frame(true, .ping, "", false, null);
    try conn.queue_frame(ping);

    try testing.expectEqual(@as(usize, 2), conn.tx_pending());
    const head = &conn.tx_queue.buffer[conn.tx_queue.head];
    try testing.expectEqual(@as(u8, 0x82), head.header_buf[0]);
    try testing.expectEqual(@as(usize, 1), head.header_sent);
}

test "Connection: ping priority preserves fragment state" {
    var nodes: [8]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    const start = try conn.prepare_frame(false, .text, "ab", false, null);
    try conn.queue_frame(start);
    try testing.expectEqual(root.Opcode.text, conn.tx_fragment.opcode.?);
    try testing.expectEqual(@as(u64, 2), conn.tx_fragment.message_len);

    const ping = try conn.prepare_frame(true, .ping, "", false, null);
    try conn.queue_frame(ping);
    try testing.expectEqual(root.Opcode.text, conn.tx_fragment.opcode.?);
    try testing.expectEqual(@as(u64, 2), conn.tx_fragment.message_len);
    const head = &conn.tx_queue.buffer[conn.tx_queue.head];
    try testing.expectEqual(@as(u8, 0x89), head.header_buf[0]);

    const finish = try conn.prepare_frame(true, .continuation, "cd", false, null);
    try conn.queue_frame(finish);
    try testing.expectEqual(null, conn.tx_fragment.opcode);
    try testing.expectEqual(@as(usize, 3), conn.tx_pending());
}
