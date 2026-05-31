const std = @import("std");
const Io = std.Io;

const Conf = struct {
    write_to_file: bool,
};

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_file_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
    const stderr_writer = &stderr_file_writer.interface;

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);

    if (args.len <= 4) {
        try stderr_writer.print("Usage: n a b config.json", .{});
        try stderr_writer.flush();
        std.process.exit(0);
    }

    const n = try std.fmt.parseInt(u64, args[1], 10);
    const a = try std.fmt.parseInt(u64, args[2], 10);
    const b = try std.fmt.parseInt(u64, args[3], 10);

    // load json
    const content = try std.Io.Dir.cwd().readFileAlloc(init.io, "conf.json", arena, .unlimited);
    defer arena.free(content);
    const options = std.json.ParseOptions{ .ignore_unknown_fields = true };
    const parsed_result = std.json.parseFromSlice(Conf, arena, content, options) catch |err| {
        try stderr_writer.print("Error parding the config: {}", .{err});
        try stderr_writer.flush();
        std.process.exit(1);
    };
    const conf = parsed_result.value;

    try stdout_writer.print("Computing the {d}-th fibonacci number starting with ({d}, {d})\n", .{ n, a, b });
    try stdout_writer.flush();

    const nth = try fibonacci(init.io, a, b, n, conf);

    try stdout_writer.print("nth: {d}\n", .{nth});
    try stdout_writer.flush(); // Don't forget to flush!
}

/// Computes the n-th fibonacci number
fn fibonacci(io: std.Io, a: u64, b: u64, n: u64, conf: Conf) !u64 {
    var buffer: [64 * 1024]u8 = undefined;
    const file = try std.Io.Dir.cwd().createFile(io, "./fib.txt", .{ .read = false });
    defer file.close(io);
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    var f_i2: u64 = a;
    var f_i1: u64 = b;

    if (conf.write_to_file) {
        try writer.print("{d}\n", .{f_i2});
        try writer.print("{d}\n", .{f_i1});
    }
    for (2..n) |_| {
        const f_i = f_i2 + f_i1;

        if (conf.write_to_file) {
            try writer.print("{d}\n", .{f_i});
        }

        f_i2 = f_i1;
        f_i1 = f_i;
    }

    if (conf.write_to_file) {
        try writer.flush();
    }

    return f_i1;
}
