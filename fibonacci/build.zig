const std = @import("std");
const Conf = @import("src/configuration.zig").Conf;

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const config_path = b.option([]const u8, "config", "Path to config JSON") orelse "conf.json";

    const conf_content = try std.Io.Dir.cwd().readFileAlloc(b.graph.io, config_path, b.allocator, .unlimited);
    const parsed = try std.json.parseFromSlice(Conf, b.allocator, conf_content, .{ .ignore_unknown_fields = true });
    defer parsed.deinit();

    const build_options = b.addOptions();
    // what will be inside the import on src/main.zig
    build_options.addOption(Conf, "conf", parsed.value); // this is the name of the variable!

    const exe = b.addExecutable(.{
        .name = "fib_worker",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    // the name of the import in src/main.zig
    exe.root_module.addOptions("input-json", build_options);

    b.installArtifact(exe);

    // 5. Allow `zig build run -Dconfig=... -- <n> <a> <b>`
    const run_cmd = b.addRunArtifact(exe);
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
    run_cmd.step.dependOn(b.getInstallStep());

    const run_step = b.step("run", "Run the fib worker");
    run_step.dependOn(&run_cmd.step);
}
