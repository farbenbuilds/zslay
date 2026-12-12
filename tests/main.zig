const std = @import("std");
const root = @import("zslay");

comptime {
    std.testing.refAllDecls(root);
    _ = @import("types_tests.zig");
    _ = @import("queue_tests.zig");
    _ = @import("frame_tests.zig");
    _ = @import("conn_tests.zig");
    _ = @import("event_tests.zig");
    _ = @import("c_api_tests.zig");
    _ = @import("fuzz_tests.zig");
}
