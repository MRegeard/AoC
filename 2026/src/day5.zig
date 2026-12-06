const std = @import("std");
const lib = @import("aoclib");

const file_path = "../input/2026/day5.txt";

//const content = "[9] [*9] [/2] [1->9] [oct] [bksp]\n";

pub fn results(config: lib.Config) !struct { usize, usize } {
    const content = try lib.getFileContent(config, file_path);

    var list: std.ArrayList(Instruction) = try .initCapacity(config.allocator, 10);
    defer list.deinit(config.allocator);

    std.debug.assert(std.mem.endsWith(u8, content, "\n"));
    var it = std.mem.tokenizeScalar(u8, content[0 .. content.len - 1], ' ');

    while (it.next()) |instr| {
        try list.append(config.allocator, try .initFromString(instr));
    }
    try list.append(config.allocator, .none);

    return .{ try puzzle1(config, list.items), puzzle2(list.items) };
}

fn eqlWildCard(comptime T: type, a: []const T, b: []const T, wildcard: T) bool {
    if (a.len != b.len) return false;
    if (a.len == 0 or a.ptr == b.ptr) return true;

    for (a, b) |a_elem, b_elem| {
        if ((a_elem == wildcard) or (b_elem == wildcard)) {
            continue;
        }
        if (a_elem != b_elem) return false;
    }
    return true;
}

fn replaceDigit(n: usize, a: usize, b: usize) usize {
    std.debug.assert(a < 10 and b < 10);
    if (n == 0) return if (a == 0) b else 0;

    var rest = n;
    var place: usize = 1;
    var result: usize = 0;
    while (rest > 0) : (rest /= 10) {
        const d = rest % 10;
        result += (if (d == a) b else d) * place;
        if (rest >= 10) place *= 10;
    }
    return result;
}

fn toOctal(n: usize) usize {
    var rest = n;
    var place: usize = 1;
    var result: usize = 0;
    while (rest > 0) : (rest /= 8) {
        result += (rest % 8) * place;
        if (rest >= 8) place *= 10;
    }
    return result;
}

fn BKSP(n: usize) usize {
    if (n < 10) return 0;
    return @divFloor(n, 10);
}

const InstructionSet = enum {
    append,
    multiply,
    divid,
    replace,
    oct,
    bksp,
    none,
};

pub const Instruction = union(InstructionSet) {
    const Self = @This();

    append: usize,
    multiply: usize,
    divid: usize,
    replace: struct { usize, usize },
    oct: void,
    bksp: void,
    none: void,

    pub fn initFromString(str: []const u8) !Self {
        const len = str.len;
        if (eqlWildCard(u8, str, "[#]", '#')) {
            return .{ .append = try std.fmt.parseInt(usize, str[1 .. len - 1], 10) };
        }
        if (eqlWildCard(u8, str, "[*#]", '#')) {
            return .{ .multiply = try std.fmt.parseInt(usize, str[2 .. len - 1], 10) };
        }
        if (eqlWildCard(u8, str, "[/#]", '#')) {
            return .{ .divid = try std.fmt.parseInt(u8, str[2 .. len - 1], 10) };
        }
        if (eqlWildCard(u8, str, "[#->#]", '#')) {
            const dash_pos = std.mem.findScalar(u8, str, '-').?;
            return .{ .replace = .{
                try std.fmt.parseInt(usize, str[1..dash_pos], 10),
                try std.fmt.parseInt(usize, str[dash_pos + 2 .. len - 1], 10),
            } };
        }
        if (std.mem.eql(u8, str, "[oct]")) return .oct;
        if (std.mem.eql(u8, str, "[bksp]")) return .bksp;
        unreachable;
    }

    pub fn apply(self: Self, current: usize) usize {
        switch (self) {
            .append => |a| {
                if (current == 0) return a;
                var shift: usize = 10;
                while (shift <= a) shift *= 10;
                return current * shift + a;
            },
            .multiply => |m| return current * m,
            .divid => |d| return @divFloor(current, d),
            .replace => |rep| return replaceDigit(current, rep.@"0", rep.@"1"),
            .oct => return toOctal(current),
            .bksp => return BKSP(current),
            .none => return current,
        }
    }

    pub fn format(
        self: @This(),
        writer: *std.Io.Writer,
    ) std.Io.Writer.Error!void {
        switch (self) {
            .append => |a| try writer.print("Append: {d}", .{a}),
            .multiply => |m| try writer.print("Multiply: {d}", .{m}),
            .divid => |d| try writer.print("Divid: {d}", .{d}),
            .replace => |rep| try writer.print("Replace: {d} -> {d}", .{ rep.@"0", rep.@"1" }),
            .oct => try writer.writeAll("Octal"),
            .bksp => try writer.writeAll("BKSP"),
            .none => try writer.writeAll("None"),
        }
    }
};

pub fn CombinationIterator(comptime n: usize) type {
    return struct {
        const Self = @This();

        list: []const Instruction,
        seek: [n]usize = @splat(0),
        done: bool,

        pub fn init(instructions: []const Instruction) Self {
            return .{ .list = instructions, .done = instructions.len == 0 };
        }

        pub fn next(self: *Self) ?[n]Instruction {
            if (self.done) return null;
            var ret: [n]Instruction = undefined;
            for (&ret, self.seek) |*r, s| r.* = self.list[s];
            self.done = !self.advanceSeek();
            return ret;
        }

        pub fn advanceSeek(self: *Self) bool {
            var idx: usize = n;
            while (idx > 0) {
                idx -= 1;
                self.seek[idx] += 1;
                if (self.seek[idx] < self.list.len) return true;
                self.seek[idx] = 0;
            }
            return false;
        }
    };
}

pub fn puzzle1(config: lib.Config, instructions: []const Instruction) !usize {
    var map: std.AutoHashMapUnmanaged(usize, void) = .empty;
    defer map.deinit(config.allocator);

    var instr_it = CombinationIterator(3).init(instructions);
    while (instr_it.next()) |instr_array| {
        var current: usize = 0;
        for (instr_array) |instr| {
            current = instr.apply(current);
        }
        try map.put(config.allocator, current, {});
    }

    var sum: usize = 0;
    var key_iterator = map.keyIterator();
    while (key_iterator.next()) |num| {
        sum += num.*;
    }
    return sum;
}

pub fn puzzle2(instructions: []const Instruction) usize {
    var visited: std.StaticBitSet(10000) = .empty;
    visited.set(0);

    var explore: std.StaticBitSet(10000) = .empty;
    explore.set(0);

    while (explore.count() > 0) {
        var buf: std.StaticBitSet(10000) = .empty;
        var bit_iterator = explore.iterator(.{});
        while (bit_iterator.next()) |idx| {
            for (instructions) |instr| {
                const res = instr.apply(idx);
                if (res >= 10000) continue;
                if (!visited.isSet(res)) {
                    buf.set(res);
                    visited.set(res);
                }
            }
        }
        explore = buf;
    }
    var sum: usize = 0;
    var it = visited.iterator(.{});
    while (it.next()) |idx| {
        sum += idx;
    }
    return sum;
}
