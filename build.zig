const std = @import("std");

const TestSourceModules = struct {
    root: *std.Build.Module,
    c_api: *std.Build.Module,
};

// Both the Debug and ReleaseSafe test artifacts analyze the production graph
// under the same optimize model, and Zig allows each source file in only one
// module per graph. Build one graph per optimize model, then bind it to the
// tests under the named `zslay` and `c_api` imports.
fn add_test_source_modules(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) TestSourceModules {
    const types = b.createModule(.{
        .root_source_file = b.path("src/types.zig"),
        .target = target,
        .optimize = optimize,
    });
    const queue = b.createModule(.{
        .root_source_file = b.path("src/queue.zig"),
        .target = target,
        .optimize = optimize,
    });
    const frame = b.createModule(.{
        .root_source_file = b.path("src/frame.zig"),
        .target = target,
        .optimize = optimize,
    });
    frame.addImport("types.zig", types);

    const event = b.createModule(.{
        .root_source_file = b.path("src/event.zig"),
        .target = target,
        .optimize = optimize,
    });
    event.addImport("types.zig", types);
    event.addImport("frame.zig", frame);
    event.addImport("queue.zig", queue);

    const root = b.createModule(.{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    root.addImport("types.zig", types);
    root.addImport("frame.zig", frame);
    root.addImport("queue.zig", queue);
    root.addImport("event.zig", event);

    const c_api = b.createModule(.{
        .root_source_file = b.path("src/c_api.zig"),
        .target = target,
        .optimize = optimize,
    });
    c_api.addImport("types.zig", types);
    c_api.addImport("frame.zig", frame);
    c_api.addImport("event.zig", event);

    return .{ .root = root, .c_api = c_api };
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // export pure Zig module
    const zslay = b.addModule("zslay", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    // build C-compatible static library
    const lib = b.addLibrary(.{
        .linkage = .static,
        .name = "zslay",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/c_api.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    lib.installHeader(b.path("include/zslay.h"), "zslay.h");
    b.installArtifact(lib);

    // build the C ABI smoke test against the static library
    // Linux uses a static musl target so sandboxed Nix checks can spawn the binary
    const smoke_target = if (target.result.os.tag == .linux)
        b.resolveTargetQuery(.{
            .cpu_arch = target.result.cpu.arch,
            .os_tag = .linux,
            .abi = .musl,
        })
    else
        target;

    const c_smoke = b.addExecutable(.{
        .name = "c_api_smoke",
        .root_module = b.createModule(.{
            .target = smoke_target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    c_smoke.root_module.addCSourceFile(.{
        .file = b.path("tests/c_api_smoke.c"),
        .flags = &.{ "-std=c11", "-Wall", "-Wextra", "-Werror" },
    });
    c_smoke.root_module.addIncludePath(b.path("include"));
    c_smoke.root_module.linkLibrary(lib);

    const run_c_smoke = b.addRunArtifact(c_smoke);

    // build and run the benchmark executable
    const bench = b.addExecutable(.{
        .name = "zslay-bench",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests/bench.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    bench.root_module.addImport("zslay", zslay);

    const bench_step = b.step("bench", "Build and run the zslay benchmark");
    bench_step.dependOn(&b.addRunArtifact(bench).step);

    // Build the localhost WebSocket echo adapter used by the network benchmark.
    const echo_server = b.addExecutable(.{
        .name = "zslay-echo-server",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    echo_server.root_module.addCSourceFile(.{
        .file = b.path("benchmarks/echo_server.c"),
        .flags = &.{ "-std=c11", "-Wall", "-Wextra", "-Werror" },
    });
    echo_server.root_module.addIncludePath(b.path("include"));
    echo_server.root_module.linkLibrary(lib);
    const echo_step = b.step("bench-echo", "Build the network echo benchmark server");
    echo_step.dependOn(&b.addInstallArtifact(echo_server, .{}).step);

    // setup local unit tests
    const lib_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    const test_sources = add_test_source_modules(b, target, optimize);
    lib_tests.root_module.addImport("zslay", test_sources.root);
    lib_tests.root_module.addImport("c_api", test_sources.c_api);

    const run_lib_tests = b.addRunArtifact(lib_tests);

    // exercise the same suite with the release safety model used by distributed artifacts
    const lib_tests_safe = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests/main.zig"),
            .target = target,
            .optimize = .safe,
        }),
    });
    const safe_test_sources = add_test_source_modules(b, target, .safe);
    lib_tests_safe.root_module.addImport("zslay", safe_test_sources.root);
    lib_tests_safe.root_module.addImport("c_api", safe_test_sources.c_api);
    const run_lib_tests_safe = b.addRunArtifact(lib_tests_safe);

    const test_step = b.step("test", "Run unit tests for zslay");
    test_step.dependOn(&run_lib_tests.step);
    test_step.dependOn(&run_lib_tests_safe.step);
    test_step.dependOn(&run_c_smoke.step);

    const check_step = b.step("check", "Run semantic linter");
    check_step.dependOn(&lib.step);
    check_step.dependOn(&lib_tests.step);
    check_step.dependOn(&lib_tests_safe.step);
    check_step.dependOn(&c_smoke.step);
    check_step.dependOn(&bench.step);
}
