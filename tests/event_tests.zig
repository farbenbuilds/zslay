const std = @import("std");
const testing = std.testing;
const root = @import("zslay");
const support = @import("support.zig");
const init_conn = support.init_conn;
const load_header = support.load_header;

test "Event: advance_tx drains completed nodes within the queue bound" {
    var nodes: [3]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    for (0..nodes.len) |_| {
        const node = try conn.prepare_frame(true, .text, "", false, null);
        try conn.queue_frame(node);
    }

    for (&nodes) |*node| {
        node.header_sent = node.header_len;
        node.payload_sent = node.payload.len;
    }

    try testing.expectEqual(null, conn.advance_tx());
    try testing.expectEqual(@as(usize, 0), conn.tx_pending());
}

test "Event: fragmented message length accepts the exact limit" {
    var nodes: [1]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .client, 10, 10);

    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x01, 6 }));
    try conn.advance_payload_read(6);
    try conn.complete_frame();

    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x80, 4 }));
    try conn.advance_payload_read(4);
    try conn.complete_frame();
    try testing.expectEqual(null, conn.rx_fragment.opcode);

    conn = try init_conn(&nodes, .client, 10, 10);
    try testing.expectEqual(root.RxAction.need_payload, try load_header(&conn, &[_]u8{ 0x01, 6 }));
    try conn.advance_payload_read(6);
    try conn.complete_frame();
    try testing.expectError(error.PayloadTooLarge, load_header(&conn, &[_]u8{ 0x80, 5 }));
}

test "Event: control payload maximum boundary" {
    var nodes: [1]root.FrameNode = undefined;
    const conn = try init_conn(&nodes, .server, 1024, 1024);

    const max_payload: [125]u8 = @splat(0);
    const over_payload: [126]u8 = @splat(0);

    _ = try conn.prepare_frame(true, .ping, &max_payload, false, null);
    try testing.expectError(
        error.ProtocolError,
        conn.prepare_frame(true, .ping, &over_payload, false, null),
    );
}

test "Event: advance_tx stops at a partial head and preserves later nodes" {
    var nodes: [3]root.FrameNode = undefined;
    var conn = try init_conn(&nodes, .server, 1024, 1024);

    for (0..nodes.len) |_| {
        const node = try conn.prepare_frame(true, .text, "", false, null);
        try conn.queue_frame(node);
    }

    nodes[0].header_sent = 1;
    nodes[1].header_sent = nodes[1].header_len;
    nodes[2].header_sent = nodes[2].header_len;

    try testing.expectEqual(root.TxAction.write_header, conn.advance_tx().?);
    try testing.expectEqual(@as(usize, 3), conn.tx_pending());
    try testing.expectEqual(@as(usize, 1), conn.get_tx_header_buffer().len);

    nodes[0].header_sent = nodes[0].header_len;
    try testing.expectEqual(null, conn.advance_tx());
    try testing.expectEqual(@as(usize, 0), conn.tx_pending());
}
