const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdout_writer = std.Io.File.stdout().writerStreaming(io, &.{});
    const stdout = &stdout_writer.interface;

    try stdout.writeAll("Hello from trolley!\n\n");
    try stdout.writeAll("This is a minimal trolley example.\n\n");

    const hello_from = init.environ_map.get("HELLO_FROM") orelse "(not set)";
    const lang = init.environ_map.get("LANG") orelse "(not set)";

    try stdout.print("HELLO_FROM = {s}\n", .{hello_from});
    try stdout.print("LANG       = {s}\n\n", .{lang});

    try stdout.writeAll("Press Enter to exit.\n");

    var read_buf: [1]u8 = undefined;
    var slices = [_][]u8{&read_buf};
    _ = std.Io.File.stdin().readStreaming(io, &slices) catch {};
}
