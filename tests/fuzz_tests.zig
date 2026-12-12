const std = @import("std");
const testing = std.testing;
const root = @import("zslay");
const support = @import("support.zig");
const init_conn = support.init_conn;
fn fuzz_rx_bytes(_: void, smith: *testing.Smith) anyerror!void {
    var input_buf: [root.MaxFrameHeaderLen]u8 = undefined;
    const input_len: usize = @intCast(smith.slice(&input_buf));
    const input = input_buf[0..input_len];

    _ = root.decode_header(input) catch {};

    var rx_nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&rx_nodes, .server, 1 << 20, 1 << 20);

    var offset: usize = 0;
    while (offset < input.len) {
        const dst = conn.get_header_buffer();
        const read_len = @min(dst.len, input.len - offset);
        if (read_len == 0) return;
        @memcpy(dst[0..read_len], input[offset .. offset + read_len]);
        try conn.advance_header_read(read_len);
        offset += read_len;

        const action = conn.advance_rx() catch return;
        switch (action) {
            .need_header => {},
            .need_payload => {
                conn.reset_rx();
                return;
            },
            .emit_frame => try conn.complete_frame(),
            _ => return,
        }
    }
}

test "Fuzz: arbitrary header bytes never panic" {
    try testing.fuzz({}, fuzz_rx_bytes, .{
        .corpus = &.{
            "",
            "\x81",
            "\x81\x85",
            "\x81\x85\x01\x02\x03\x04",
            "\x82\x7e\xff\xff\x01\x02\x03\x04",
            "\x82\x7f\x80\x00\x00\x00\x00\x00\x00\x00\x01\x02\x03\x04",
            "\x01\x80\x01\x02\x03\x04",
        },
    });
}

test "Fuzz: deterministic receive stress" {
    var prng = std.Random.DefaultPrng.init(0x5EED_2026);
    const random = prng.random();

    var rx_nodes: [4]root.FrameNode = undefined;
    var conn = try init_conn(&rx_nodes, .client, 1 << 20, 1 << 20);

    const iterations = 5_000;
    for (0..iterations) |_| {
        conn.reset_rx();
        random.bytes(&conn.header_buf);
        conn.header_bytes_read = random.intRangeAtMost(usize, 0, conn.header_buf.len);

        const action = conn.advance_rx() catch continue;
        if (action != .need_payload) continue;

        const decoded = conn.decoded_header orelse continue;
        if (conn.payload_bytes_processed > decoded.payload_len) continue;

        const remaining = decoded.payload_len - conn.payload_bytes_processed;
        const step = random.intRangeAtMost(u64, 0, remaining);
        conn.advance_payload_read(step) catch continue;
        if (step == remaining) {
            try conn.complete_frame();
        } else {
            conn.reset_rx();
        }
    }
}
