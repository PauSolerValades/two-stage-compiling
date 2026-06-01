const std = @import("std");
const Io = std.Io;

// this is type Conf, the type in the configuration.zig, but due to import shenanigans cannot be annotated
const conf = @import("input-json").conf;

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;
    const args = try init.minimal.args.toSlice(arena);

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
    const stderr = &stderr_writer.interface;

    if (args.len <= 3) {
        try stderr.print("Usage: {s} n a b\n", .{args[0]});
        try stderr.flush();
        std.process.exit(1);
    }

    const n = try std.fmt.parseInt(u64, args[1], 10);
    const a = try std.fmt.parseInt(u64, args[2], 10);
    const b = try std.fmt.parseInt(u64, args[3], 10);

    try stdout.print("Computing the {d}-th fibonacci number starting with ({d}, {d})\n", .{ n, a, b });
    try stdout.flush();

    const result = try fibonacci(io, n, a, b, conf.write_to_file);

    try stdout.print("nth: {d}\n", .{result});
    try stdout.flush();
}

fn fibonacci(io: std.Io, n: u64, a: u64, b: u64, write_to_file: bool) !u64 {
    var buffer: [64 * 1024]u8 = undefined;

    var file: std.Io.File = undefined;
    var file_writer: Io.File.Writer = undefined;
    if (write_to_file) {
        file = try Io.Dir.cwd().createFile(io, "fib.txt", .{ .read = false });
        file_writer = .init(file, io, &buffer);
    }
    defer if (write_to_file) file.close(io);

    const writer = if (write_to_file) &file_writer.interface else undefined;

    var f_i2: u64 = a;
    var f_i1: u64 = b;

    if (write_to_file) {
        try writer.print("{d}\n", .{f_i2});
        try writer.print("{d}\n", .{f_i1});
    }

    for (2..n) |_| {
        const f_i = f_i2 + f_i1;

        if (write_to_file) {
            try writer.print("{d}\n", .{f_i});
        }
        f_i2 = f_i1;
        f_i1 = f_i;
    }

    if (write_to_file) {
        try writer.flush();
    }

    return f_i1;
}
