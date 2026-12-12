const root = @import("zslay");

pub fn init_conn(
    tx_buffer: []root.FrameNode,
    role: root.EndpointRole,
    max_frame_len: u64,
    max_message_len: u64,
) root.Error!root.Conn {
    return root.Conn.init(tx_buffer, .{
        .role = role,
        .max_frame_len = max_frame_len,
        .max_message_len = max_message_len,
    });
}

pub fn init_conn_with_rsv1(
    tx_buffer: []root.FrameNode,
    role: root.EndpointRole,
    max_frame_len: u64,
    max_message_len: u64,
    allow_rsv1: bool,
) root.Error!root.Conn {
    return root.Conn.init(tx_buffer, .{
        .role = role,
        .max_frame_len = max_frame_len,
        .max_message_len = max_message_len,
        .allow_rsv1 = allow_rsv1,
    });
}

pub fn load_header(conn: *root.Conn, raw: []const u8) root.Error!root.RxAction {
    var offset: usize = 0;

    while (offset < raw.len) {
        const dst = conn.get_header_buffer();
        const read_len = @min(dst.len, raw.len - offset);
        @memcpy(dst[0..read_len], raw[offset .. offset + read_len]);
        try conn.advance_header_read(read_len);
        offset += read_len;

        const action = try conn.advance_rx();
        if (action != .need_header) return action;
    }

    return conn.advance_rx();
}
