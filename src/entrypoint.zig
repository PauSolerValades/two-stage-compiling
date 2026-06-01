const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_file_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
    const stderr_writer = &stderr_file_writer.interface;

    const args = try init.minimal.args.toSlice(arena);

    if (args.len <= 4) {
        try stderr_writer.print("Usage: {s} n a b config.json\n", .{args[0]});
        try stderr_writer.flush();
        std.process.exit(1);
    }

    const n = args[1];
    const a = args[2];
    const b = args[3];
    const config_path = args[4];

    // The child runs in fibonacci/, adjust relative path
    const inner_config = try std.fmt.allocPrint(arena, "../{s}", .{config_path});

    // Format the -Dconfig=<path> flag
    const config_arg = try std.fmt.allocPrint(arena, "-Dconfig={s}", .{inner_config});

    // Spawn: zig build run -Dconfig=<path> -- <n> <a> <b>
    // inside the fibonacci/ directory
    var child = try std.process.spawn(io, .{
        .argv = &.{ "zig", "build", "run", config_arg, "--", n, a, b },
        .cwd = .{ .path = "fibonacci" },
        .stdin = .inherit,
        .stdout = .inherit,
        .stderr = .inherit,
    });

    const term = try child.wait(io);

    switch (term) {
        .exited => |code| if (code != 0) std.process.exit(code),
        else => std.process.exit(1),
    }
}
