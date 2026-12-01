const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const tws: []const u8 = "  "; // tws: two white space; for printing

pub fn getFileContent(io: Io, allocator: Allocator, file_path: []const u8) ![]u8 {
    const file = try Io.Dir.cwd().openFile(io, file_path, .{});
    defer file.close(io);

    var buf: [1024]u8 = undefined;
    var file_reader = file.reader(io, &buf);
    const reader = &file_reader.interface;

    const content = try reader.allocRemaining(allocator, .unlimited);
    return content;
}

pub fn getResults(comptime day: type, io: Io, allocator: Allocator) !Result(day) {
    var res: Result(day) = .{};
    const res_info = @typeInfo(Result(day)).@"struct";
    const fields = res_info.fields;
    const p1_child = @typeInfo(fields[0].type).optional.child;
    const p2_child = @typeInfo(fields[1].type).optional.child;
    if (Result(day).shared) {
        res.p1, res.p2 = try day.shared(io, allocator);
        return res;
    }
    if (@typeInfo(p1_child) == .void) {
        return res;
    } else {
        res.p1 = try day.puzzle1(io, allocator);
    }
    if (@typeInfo(p2_child) == .void) {
        return res;
    } else {
        res.p2 = try day.puzzle2(io, allocator);
    }
    return res;
}

fn Payload(comptime T: type) type {
    return switch (@typeInfo(T)) {
        .error_union => |eu| return eu.payload,
        else => return T,
    };
}

fn ReturnOf(comptime T: type, comptime decl_name: []const u8) type {
    if (!@hasDecl(T, decl_name)) return void;
    const F = @TypeOf(@field(T, decl_name));
    return Payload(@typeInfo(F).@"fn".return_type.?);
}

pub fn Result(comptime day: type) type {
    const ret_p1, const ret_p2, const is_shared = blk: {
        if (@hasDecl(day, "shared")) {
            const ReturnTuple = Payload(@typeInfo(@TypeOf(day.shared)).@"fn".return_type.?);
            const fields = @typeInfo(ReturnTuple).@"struct".fields;
            break :blk .{ fields[0].type, fields[1].type, true };
        }
        break :blk .{ ReturnOf(day, "puzzle1"), ReturnOf(day, "puzzle2"), false };
    };

    return struct {
        pub const name = blk: {
            const day_str = @typeName(day);
            var i: usize = day_str.len;
            while (i > 0 and std.ascii.isDigit(day_str[i - 1])) i -= 1;
            break :blk "Day " ++ day_str[i..];
        };
        pub const shared = is_shared;
        p1: ?ret_p1 = null,
        p2: ?ret_p2 = null,

        pub fn format(
            self: @This(),
            writer: *std.Io.Writer,
        ) std.Io.Writer.Error!void {
            try writer.print("{s}:\n", .{name});
            try writer.print("{s}", .{tws});
            if (self.p1) |res_p1| {
                try writer.print("Puzzle 1: {any}\n", .{res_p1});
            } else {
                try writer.writeAll("Puzzle 1: --\n");
            }

            try writer.print("{s}", .{tws});
            if (self.p2) |res_p2| {
                try writer.print("Puzzle 2: {any}", .{res_p2});
            } else {
                try writer.writeAll("Puzzle 2: --");
            }
        }
    };
}
