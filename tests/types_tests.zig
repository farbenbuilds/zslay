const std = @import("std");
const testing = std.testing;
const root = @import("zslay");

test "DOD: Memory Layouts and Sizes" {
    // DOD rule: flatten data structures, use packed struct for exact layout
    try testing.expectEqual(2, @sizeOf(root.FrameHeader));
    try testing.expectEqual(4, @sizeOf(root.MaskingKey));
    try testing.expectEqual(16, @bitSizeOf(root.FrameHeader));
}

test "Types: wire bit offsets and control classification" {
    try testing.expectEqual(0, @bitOffsetOf(root.FrameHeader, "opcode"));
    try testing.expectEqual(4, @bitOffsetOf(root.FrameHeader, "rsv3"));
    try testing.expectEqual(5, @bitOffsetOf(root.FrameHeader, "rsv2"));
    try testing.expectEqual(6, @bitOffsetOf(root.FrameHeader, "rsv1"));
    try testing.expectEqual(7, @bitOffsetOf(root.FrameHeader, "fin"));
    try testing.expectEqual(8, @bitOffsetOf(root.FrameHeader, "payload_len"));
    try testing.expectEqual(15, @bitOffsetOf(root.FrameHeader, "mask"));

    try testing.expectEqual(14, root.MaxFrameHeaderLen);
    try testing.expectEqual(@as(u64, 0x7fff_ffff_ffff_ffff), root.MaxPayloadLen);

    try testing.expect(root.Opcode.close.is_control());
    try testing.expect(root.Opcode.ping.is_control());
    try testing.expect(root.Opcode.pong.is_control());
    try testing.expect(!root.Opcode.continuation.is_control());
    try testing.expect(!root.Opcode.text.is_control());
    try testing.expect(!root.Opcode.binary.is_control());
    try testing.expect(!@as(root.Opcode, @fromBackingInt(3)).is_control());
}

test "Types: wire conversion rejects unknown opcodes and roles" {
    try testing.expectEqual(root.Opcode.continuation, root.Opcode.from_wire(0x0).?);
    try testing.expectEqual(root.Opcode.text, root.Opcode.from_wire(0x1).?);
    try testing.expectEqual(root.Opcode.binary, root.Opcode.from_wire(0x2).?);
    try testing.expectEqual(root.Opcode.close, root.Opcode.from_wire(0x8).?);
    try testing.expectEqual(root.Opcode.ping, root.Opcode.from_wire(0x9).?);
    try testing.expectEqual(root.Opcode.pong, root.Opcode.from_wire(0xa).?);
    try testing.expectEqual(null, root.Opcode.from_wire(0x3));
    try testing.expect(root.Opcode.close.is_known());
    try testing.expect(!@as(root.Opcode, @fromBackingInt(3)).is_known());

    try testing.expectEqual(root.EndpointRole.client, root.EndpointRole.from_wire(0).?);
    try testing.expectEqual(root.EndpointRole.server, root.EndpointRole.from_wire(1).?);
    try testing.expectEqual(null, root.EndpointRole.from_wire(2));
}

test "Types: named wire constants preserve layout invariants" {
    try testing.expectEqual(@as(usize, 2), root.types.BaseHeaderLen);
    try testing.expectEqual(@as(usize, 2), root.types.ExtendedLength16Len);
    try testing.expectEqual(@as(usize, 8), root.types.ExtendedLength64Len);
    try testing.expectEqual(@as(u64, 125), root.types.ControlPayloadMax);
    try testing.expectEqual(@as(u64, 126), root.types.ExtendedLength16Threshold);
    try testing.expectEqual(@as(u64, 65_536), root.types.ExtendedLength64Threshold);
    try testing.expectEqual(@as(u7, 126), root.types.ExtendedLength16Marker);
    try testing.expectEqual(@as(u7, 127), root.types.ExtendedLength64Marker);

    try testing.expectEqual(root.types.BaseHeaderLen, @sizeOf(root.FrameHeader));
    try testing.expectEqual(root.types.BaseHeaderLen * 8, @bitSizeOf(root.FrameHeader));
    try testing.expectEqual(
        root.types.BaseHeaderLen + root.types.ExtendedLength64Len + root.MaskingKeyLen,
        root.MaxFrameHeaderLen,
    );
    try testing.expectEqual(root.MaskingKeyLen, @sizeOf(root.MaskingKey));
    try testing.expect(root.types.ControlPayloadMax <= root.MaxPayloadLen);
}
