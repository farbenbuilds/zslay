const std = @import("std");
const testing = std.testing;
const root = @import("zslay");

test "Frame: decode simple unmasked text frame" {
    // 0x81 (FIN + TEXT) 0x05 (length 5) -> "Hello"
    const raw = [_]u8{ 0x81, 0x05 };
    const decoded = try root.decode_header(&raw);

    try testing.expectEqual(5, decoded.payload_len);
    try testing.expectEqual(2, decoded.header_len);
    try testing.expectEqual(null, decoded.masking_key);

    try testing.expect(decoded.header.fin);
    try testing.expectEqual(@backingInt(root.Opcode.text), decoded.header.opcode);
    try testing.expect(!decoded.header.mask);
}

test "Frame: encode and decode masked binary frame with extended length" {
    var buf: [16]u8 = undefined;

    const header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.binary),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 126,
        .mask = true,
    };

    const key = root.MaskingKey{ 0x1, 0x2, 0x3, 0x4 };

    const size = try root.encode_header(&buf, header, 200, key);
    try testing.expectEqual(8, size); // 2 base + 2 extended len + 4 mask

    const decoded = try root.decode_header(buf[0..size]);
    try testing.expectEqual(200, decoded.payload_len);
    try testing.expectEqual(8, decoded.header_len);
    try testing.expectEqual(key, decoded.masking_key.?);
    try testing.expect(decoded.header.fin);
    try testing.expect(decoded.header.mask);
    try testing.expectEqual(@backingInt(root.Opcode.binary), decoded.header.opcode);
}

test "Frame: XOR masking (vectorized and scalar paths)" {
    var buf = [_]u8{ 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99 };
    const key = root.MaskingKey{ 0xA, 0xB, 0xC, 0xD };

    root.mask(&buf, key, 0);
    try testing.expect(buf[0] != 0x11);

    root.mask(&buf, key, 0);
    try testing.expectEqualSlices(u8, &[_]u8{ 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99 }, &buf);
}

test "Frame: masking respects key rotation offset" {
    var buf = [_]u8{ 0x00, 0x00, 0x00, 0x00, 0x00 };
    const key = root.MaskingKey{ 0x1, 0x2, 0x3, 0x4 };

    root.mask(&buf, key, 3);
    try testing.expectEqualSlices(u8, &[_]u8{ 0x4, 0x1, 0x2, 0x3, 0x4 }, &buf);
}

test "Frame: masking offset wraps past key length" {
    const plain = [_]u8{ 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77 };
    const key = root.MaskingKey{ 0xAA, 0xBB, 0xCC, 0xDD };

    var wrapped = plain;
    var direct = plain;

    root.mask(&wrapped, key, 5);
    root.mask(&direct, key, 1);

    try testing.expectEqualSlices(u8, &direct, &wrapped);
}

test "Frame: serialized size boundaries" {
    try testing.expectEqual(2, try root.get_serialized_size(0, false));
    try testing.expectEqual(6, try root.get_serialized_size(125, true));
    try testing.expectEqual(4, try root.get_serialized_size(126, false));
    try testing.expectEqual(8, try root.get_serialized_size(126, true));
    try testing.expectEqual(10, try root.get_serialized_size(65536, false));
    try testing.expectEqual(14, try root.get_serialized_size(65536, true));
    try testing.expectEqual(10, try root.get_serialized_size(root.MaxPayloadLen, false));
    try testing.expectError(error.InvalidLength, root.get_serialized_size(root.MaxPayloadLen + 1, false));
}

test "Frame: encode derives the wire marker from the payload length" {
    var buf: [16]u8 = @splat(0xa5);
    const key = root.MaskingKey{ 1, 2, 3, 4 };

    const short_header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.text),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 5,
        .mask = false,
    };

    try testing.expectError(error.ProtocolError, root.encode_header(&buf, short_header, 70000, null));
    try testing.expectEqualSlices(u8, &@as([16]u8, @splat(0xa5)), &buf);

    var ping_header = short_header;
    ping_header.opcode = @backingInt(root.Opcode.ping);
    ping_header.payload_len = 0;
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, ping_header, 1000, null));

    try testing.expectEqual(2, try root.encode_header(&buf, short_header, 5, null));
    try testing.expectEqual(@as(u8, 5), buf[1] & 0x7f);

    var masked = short_header;
    masked.mask = true;
    try testing.expectError(error.MaskingKeyRequired, root.encode_header(&buf, masked, 5, null));
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, short_header, 5, key));

    var empty_header = short_header;
    empty_header.payload_len = 0;
    var empty: [0]u8 = .{};
    try testing.expectError(error.BufferTooShort, root.encode_header(&empty, empty_header, 0, null));
}

test "Frame: masking matches a byte-wise reference at every offset" {
    const key = root.MaskingKey{ 0xA5, 0x5A, 0x11, 0xEE };
    const lengths = [_]usize{ 0, 1, 3, 4, 7, 8, 9, 15, 16, 17, 31, 32, 33 };

    for (lengths) |len| {
        for (0..8) |offset| {
            var original: [64]u8 = undefined;
            for (&original, 0..) |*byte, index| byte.* = @truncate(index *% 37);

            var masked = original;
            var expected = original;
            for (expected[0..len], 0..) |*byte, index| {
                byte.* ^= key[(offset + index) % key.len];
            }

            root.mask(masked[0..len], key, offset);
            try testing.expectEqualSlices(u8, expected[0..len], masked[0..len]);

            root.mask(masked[0..len], key, offset);
            try testing.expectEqualSlices(u8, original[0..len], masked[0..len]);
        }
    }
}

test "Frame: header byte count follows wire markers and mask bit" {
    try testing.expectEqual(2, root.header_bytes_needed(0x01));
    try testing.expectEqual(4, root.header_bytes_needed(0x7e));
    try testing.expectEqual(10, root.header_bytes_needed(0x7f));
    try testing.expectEqual(6, root.header_bytes_needed(0x81));
    try testing.expectEqual(8, root.header_bytes_needed(0xfe));
    try testing.expectEqual(14, root.header_bytes_needed(0xff));
}

test "Frame: close validation rejects oversized and one-byte payloads" {
    var oversized: [126]u8 = @splat(0);
    std.mem.writeInt(u16, oversized[0..2], 1000, .big);
    try testing.expectError(error.ProtocolError, root.validate_close_payload(&oversized));

    try testing.expectError(
        error.ProtocolError,
        root.decode_header(&[_]u8{ 0x88, 0x01 }),
    );
    try testing.expectError(
        error.ProtocolError,
        root.validate_close_payload(&[_]u8{0x03}),
    );
}

test "Frame: reject inconsistent extended length markers before writing" {
    const base = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.binary),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 126,
        .mask = false,
    };

    var short_buf: [2]u8 = @splat(0xa5);
    try testing.expectError(error.ProtocolError, root.encode_header(&short_buf, base, 125, null));
    try testing.expectEqualSlices(u8, &[_]u8{ 0xa5, 0xa5 }, &short_buf);

    var marker_127 = base;
    marker_127.payload_len = 127;
    try testing.expectError(error.ProtocolError, root.encode_header(&short_buf, marker_127, 65535, null));
    try testing.expectEqualSlices(u8, &[_]u8{ 0xa5, 0xa5 }, &short_buf);
    try testing.expectError(error.InvalidLength, root.encode_header(&short_buf, marker_127, 1 << 63, null));

    var exact_126: [4]u8 = undefined;
    try testing.expectEqual(4, try root.encode_header(&exact_126, base, 126, null));
    try testing.expectEqual(4, try root.encode_header(&exact_126, base, 65535, null));

    var exact_127: [10]u8 = undefined;
    try testing.expectEqual(10, try root.encode_header(&exact_127, marker_127, 65536, null));
    try testing.expectEqual(10, try root.encode_header(&exact_127, marker_127, root.MaxPayloadLen, null));
}

test "Frame: decode canonical payload length boundaries" {
    const short = try root.decode_header(&[_]u8{ 0x82, 125 });
    try testing.expectEqual(125, short.payload_len);

    const marker_126_min = try root.decode_header(&[_]u8{ 0x82, 126, 0, 126 });
    try testing.expectEqual(126, marker_126_min.payload_len);
    const marker_126_max = try root.decode_header(&[_]u8{ 0x82, 126, 0xff, 0xff });
    try testing.expectEqual(65535, marker_126_max.payload_len);

    const marker_127_min = try root.decode_header(&[_]u8{
        0x82, 127, 0, 0, 0, 0, 0, 1, 0, 0,
    });
    try testing.expectEqual(65536, marker_127_min.payload_len);
    const marker_127_max = try root.decode_header(&[_]u8{
        0x82, 127, 0x7f, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
    });
    try testing.expectEqual(root.MaxPayloadLen, marker_127_max.payload_len);

    try testing.expectError(
        error.ProtocolError,
        root.decode_header(&[_]u8{ 0x82, 126, 0, 125 }),
    );
    try testing.expectError(
        error.ProtocolError,
        root.decode_header(&[_]u8{ 0x82, 127, 0, 0, 0, 0, 0, 0, 0xff, 0xff }),
    );
    try testing.expectError(
        error.InvalidLength,
        root.decode_header(&[_]u8{ 0x82, 127, 0x80, 0, 0, 0, 0, 0, 0, 0 }),
    );
}

test "Frame: reject reserved bits without negotiated extensions" {
    try testing.expectError(error.ProtocolError, root.decode_header(&[_]u8{ 0xc1, 0x00 }));
    try testing.expectError(error.ProtocolError, root.decode_header(&[_]u8{ 0xa1, 0x00 }));
    try testing.expectError(error.ProtocolError, root.decode_header(&[_]u8{ 0x91, 0x00 }));

    var buf: [2]u8 = undefined;
    const rsv1 = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.text),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = true,
        .fin = true,
        .payload_len = 0,
        .mask = false,
    };
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, rsv1, 0, null));

    var rsv2 = rsv1;
    rsv2.rsv1 = false;
    rsv2.rsv2 = true;
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, rsv2, 0, null));

    var rsv3 = rsv1;
    rsv3.rsv1 = false;
    rsv3.rsv3 = true;
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, rsv3, 0, null));
}

test "Frame: negotiated rsv1 decodes and encodes a first data frame" {
    const decoded = try root.decode_header_with_options(&[_]u8{ 0xc1, 0x00 }, .{ .allow_rsv1 = true });
    try testing.expect(decoded.header.rsv1);
    try testing.expect(decoded.header.fin);
    try testing.expectEqual(root.Opcode.text, root.Opcode.from_wire(decoded.header.opcode).?);
    try testing.expectError(error.ProtocolError, root.decode_header_with_options(&[_]u8{ 0xc1, 0x00 }, .{}));

    var buf: [2]u8 = undefined;
    const header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.text),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = true,
        .fin = true,
        .payload_len = 0,
        .mask = false,
    };
    try testing.expectEqual(
        @as(usize, 2),
        try root.encode_header_with_options(&buf, header, 0, null, .{ .allow_rsv1 = true }),
    );
    try testing.expectEqual(@as(u8, 0xc1), buf[0]);
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, header, 0, null));
}

test "Frame: negotiated rsv1 still rejects rsv2 and rsv3" {
    try testing.expectError(
        error.ProtocolError,
        root.decode_header_with_options(&[_]u8{ 0xa1, 0x00 }, .{ .allow_rsv1 = true }),
    );
    try testing.expectError(
        error.ProtocolError,
        root.decode_header_with_options(&[_]u8{ 0x91, 0x00 }, .{ .allow_rsv1 = true }),
    );

    var buf: [2]u8 = undefined;
    const base = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.text),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 0,
        .mask = false,
    };
    var rsv2 = base;
    rsv2.rsv2 = true;
    try testing.expectError(
        error.ProtocolError,
        root.encode_header_with_options(&buf, rsv2, 0, null, .{ .allow_rsv1 = true }),
    );
    var rsv3 = base;
    rsv3.rsv3 = true;
    try testing.expectError(
        error.ProtocolError,
        root.encode_header_with_options(&buf, rsv3, 0, null, .{ .allow_rsv1 = true }),
    );
}

test "Frame: negotiated rsv1 is a low-level bit gate" {
    const ping = try root.decode_header_with_options(&[_]u8{ 0xc9, 0x00 }, .{ .allow_rsv1 = true });
    try testing.expect(ping.header.rsv1);
    try testing.expectEqual(root.Opcode.ping, root.Opcode.from_wire(ping.header.opcode).?);

    const continuation = try root.decode_header_with_options(&[_]u8{ 0xc0, 0x00 }, .{ .allow_rsv1 = true });
    try testing.expect(continuation.header.rsv1);
    try testing.expectEqual(root.Opcode.continuation, root.Opcode.from_wire(continuation.header.opcode).?);

    var buf: [2]u8 = undefined;
    const ping_header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.ping),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = true,
        .fin = true,
        .payload_len = 0,
        .mask = false,
    };
    _ = try root.encode_header_with_options(&buf, ping_header, 0, null, .{ .allow_rsv1 = true });

    const continuation_header = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.continuation),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = true,
        .fin = true,
        .payload_len = 0,
        .mask = false,
    };
    _ = try root.encode_header_with_options(&buf, continuation_header, 0, null, .{ .allow_rsv1 = true });
}

test "Frame: validate close payload" {
    try root.validate_close_payload(&.{});

    try testing.expectError(error.ProtocolError, root.validate_close_payload(&[_]u8{0x03}));

    const accepted = [_]u16{ 1000, 1003, 1007, 1014, 3000, 4999 };
    for (accepted) |code| {
        var code_buf: [2]u8 = undefined;
        std.mem.writeInt(u16, &code_buf, code, .big);
        try root.validate_close_payload(&code_buf);
    }

    const rejected = [_]u16{ 1004, 1005, 1006, 1015, 2999, 5000 };
    for (rejected) |code| {
        var code_buf: [2]u8 = undefined;
        std.mem.writeInt(u16, &code_buf, code, .big);
        try testing.expectError(error.ProtocolError, root.validate_close_payload(&code_buf));
    }

    try root.validate_close_payload(&[_]u8{ 0x03, 0xE8, 'o', 'k' });
    try testing.expectError(error.InvalidUtf8, root.validate_close_payload(&[_]u8{ 0x03, 0xE8, 0xff, 0xfe }));
}

test "Frame: named thresholds drive serialized header sizes" {
    try testing.expectEqual(2, try root.get_serialized_size(root.types.ExtendedLength16Threshold - 1, false));
    try testing.expectEqual(4, try root.get_serialized_size(root.types.ExtendedLength16Threshold, false));
    try testing.expectEqual(4, try root.get_serialized_size(root.types.ExtendedLength64Threshold - 1, false));
    try testing.expectEqual(10, try root.get_serialized_size(root.types.ExtendedLength64Threshold, false));
}

test "Frame: control payload maximum boundary" {
    var buf: [root.MaxFrameHeaderLen]u8 = undefined;
    const max_payload: [125]u8 = @splat(0);

    const ping_max = root.FrameHeader{
        .opcode = @backingInt(root.Opcode.ping),
        .rsv3 = false,
        .rsv2 = false,
        .rsv1 = false,
        .fin = true,
        .payload_len = 125,
        .mask = false,
    };

    try testing.expectEqual(2, try root.encode_header(&buf, ping_max, max_payload.len, null));

    var ping_over = ping_max;
    ping_over.payload_len = 126;
    try testing.expectError(error.ProtocolError, root.encode_header(&buf, ping_over, 126, null));

    const decoded_max = try root.decode_header(&[_]u8{ 0x89, 125 });
    try testing.expectEqual(125, decoded_max.payload_len);
    try testing.expectError(error.ProtocolError, root.decode_header(&[_]u8{ 0x89, 126, 0, 126 }));
}
