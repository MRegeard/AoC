const std = @import("std");
const Io = std.Io;
const day1 = @import("day1.zig");
const day2 = @import("day2.zig");
const day3 = @import("day3.zig");
const day4 = @import("day4.zig");
const day5 = @import("day5.zig");
const lib = @import("aoclib");

const days = .{ day1, day2, day3, day4, day5 };

fn FuturesOf(comptime day_tuple: anytype) type {
    var types: [day_tuple.len]type = undefined;
    inline for (day_tuple, 0..) |d, i| types[i] = Io.Future(anyerror!lib.Result(d));
    return @Tuple(&types);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var buf: [1024]u8 = undefined;
    var stdout_writer = Io.File.stdout().writer(io, &buf);
    const writer: *Io.Writer = &stdout_writer.interface;

    const config: lib.Config = .initFromInit(init);

    var futures: FuturesOf(days) = undefined;
    inline for (days, 0..) |day, i| {
        futures[i] = io.async(lib.runner(day), .{config});
    }
    defer {
        inline for (0..days.len) |i| {
            if (futures[i].cancel(io)) |_| {} else |_| {}
        }
    }

    inline for (0..days.len) |i| {
        const res = try futures[i].await(io);
        try writer.print("{f}\n\n", .{res});
    }
    try writer.flush();
}
