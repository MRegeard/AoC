const std = @import("std");
const Io = std.Io;
const day1 = @import("day1.zig");
const day2 = @import("day2.zig");
const day3 = @import("day3.zig");
const day4 = @import("day4.zig");
const lib = @import("aoclib");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var buf: [1024]u8 = undefined;
    var stdout_writer = Io.File.stdout().writer(io, &buf);
    const writer: *Io.Writer = &stdout_writer.interface;

    const config: lib.Config = .initFromInit(init);

    const res_day1 = try lib.getResults(day1, config);
    try writer.print("{f}\n", .{res_day1});
    try writer.writeByte('\n');

    const res_day2 = try lib.getResults(day2, config);
    try writer.print("{f}\n", .{res_day2});
    try writer.writeByte('\n');

    const res_day3 = try lib.getResults(day3, config);
    try writer.print("{f}\n", .{res_day3});
    try writer.writeByte('\n');

    const res_day4 = try lib.getResults(day4, config);
    try writer.print("{f}\n", .{res_day4});
    try writer.writeByte('\n');

    try writer.flush();
}
