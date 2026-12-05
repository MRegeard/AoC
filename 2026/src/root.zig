const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const tws: []const u8 = "  "; // tws: two white space; for printing

pub const Config = struct {
    const Self = @This();

    io: Io,
    allocator: Allocator,

    pub fn init(io: Io, allocator: Allocator) Config {
        return .{ .io = io, .allocator = allocator };
    }

    pub fn initFromInit(init_process: std.process.Init) Config {
        return .init(init_process.io, init_process.arena.allocator());
    }
};

pub fn getFileContent(config: Config, file_path: []const u8) ![]u8 {
    const file = try Io.Dir.cwd().openFile(config.io, file_path, .{});
    defer file.close(config.io);

    var buf: [1024]u8 = undefined;
    var file_reader = file.reader(config.io, &buf);
    const reader = &file_reader.interface;

    const content = try reader.allocRemaining(config.allocator, .unlimited);
    return content;
}

pub fn getResults(comptime day: type, config: Config) !Result(day) {
    var res: Result(day) = .{};
    res.p1, res.p2 = try day.results(config);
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
    const ret_p1, const ret_p2 = blk: {
        if (@hasDecl(day, "results")) {
            const ReturnTuple = Payload(@typeInfo(@TypeOf(day.results)).@"fn".return_type.?);
            const fields = @typeInfo(ReturnTuple).@"struct".fields;
            break :blk .{ fields[0].type, fields[1].type };
        } else @compileError("Missing `result` declaration in " ++ @typeName(day));
    };

    return struct {
        pub const name = blk: {
            const day_str = @typeName(day);
            var i: usize = day_str.len;
            while (i > 0 and std.ascii.isDigit(day_str[i - 1])) i -= 1;
            break :blk "Day " ++ day_str[i..];
        };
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

pub fn runner(comptime day: type) fn (Config) anyerror!Result(day) {
    return struct {
        fn run(config: Config) anyerror!Result(day) {
            return getResults(day, config);
        }
    }.run;
}
