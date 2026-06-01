const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // First stage: compile the launcher that orchestrates the compilation
    const first_stage = b.addExecutable(.{
        .name = "nthfib",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/entrypoint.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(first_stage);

    // `zig build run -- <n> <a> <b> <config.json>`
    const run_cmd = b.addRunArtifact(first_stage);
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
    run_cmd.step.dependOn(b.getInstallStep());

    const run_step = b.step("run", "Run nthfib (n a b config.json)");
    run_step.dependOn(&run_cmd.step);
}
