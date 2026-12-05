const std = @import("std");
const lib = @import("aoclib");
const Allocator = std.mem.Allocator;

const file_path = "../input/2026/day3.txt";

const Square = struct {
    c1: Point,
    c2: Point,
    c3: Point,
    c4: Point,

    fn init(c1: Point, c2: Point, c3: Point, c4: Point) Square {
        return .{
            .c1 = c1,
            .c2 = c2,
            .c3 = c3,
            .c4 = c4,
        };
    }

    pub fn format(
        self: @This(),
        writer: *std.Io.Writer,
    ) std.Io.Writer.Error!void {
        try writer.print("SQUARE:\n  c1: {d}, {d}\n  c2: {d}, {d}\n  c3: {d}, {d}\n,  c4: {d}, {d}\n", .{
            self.c1.i,
            self.c1.j,
            self.c2.i,
            self.c2.j,
            self.c3.i,
            self.c3.j,
            self.c4.i,
            self.c4.j,
        });
    }
};

const Point = struct {
    i: isize,
    j: isize,

    pub fn isPositive(self: Point) bool {
        return self.i >= 0 and self.j >= 0;
    }
};

fn isValidSquare(square: Square, table: [][]const u8) bool {
    const n_rows = table.len;
    const n_cols = table[0].len;
    return square.c1.isPositive() and square.c1.i < n_rows and square.c1.j < n_cols and
        square.c2.isPositive() and square.c2.i < n_rows and square.c2.j < n_cols and
        square.c3.isPositive() and square.c3.i < n_rows and square.c3.j < n_cols and
        square.c4.isPositive() and square.c4.i < n_rows and square.c4.j < n_cols;
}

fn checkTrees(table: [][]const u8, square: Square) bool {
    const c1_i: usize = @intCast(square.c1.i);
    const c1_j: usize = @intCast(square.c1.j);
    const c2_i: usize = @intCast(square.c2.i);
    const c2_j: usize = @intCast(square.c2.j);
    const c3_i: usize = @intCast(square.c3.i);
    const c3_j: usize = @intCast(square.c3.j);
    const c4_i: usize = @intCast(square.c4.i);
    const c4_j: usize = @intCast(square.c4.j);
    return (table[c1_i][c1_j] == '#' and
        table[c2_i][c2_j] == '#' and
        table[c3_i][c3_j] == '#' and
        table[c4_i][c4_j] == '#');
}

fn getSquare(i: usize, j: usize, square_length: usize) Square {
    const i_i: isize = @intCast(i);
    const j_i: isize = @intCast(j);
    const square_length_i: isize = @intCast(square_length);
    return .init(
        .{ .i = i_i, .j = j_i },
        .{ .i = i_i, .j = j_i + square_length_i - 1 },
        .{ .i = i_i + square_length_i - 1, .j = j_i },
        .{ .i = i_i + square_length_i - 1, .j = j_i + square_length_i - 1 },
    );
}

fn getAllSquare(allocator: Allocator, i: usize, j: usize, square_length: usize, table: [][]const u8, list: *std.ArrayList(Square)) !void {
    const i_i: isize = @intCast(i);
    const j_i: isize = @intCast(j);
    const square_length_i: isize = @intCast(square_length);

    for (0..square_length - 1) |offset| {
        const offset_i: isize = @intCast(offset);
        const square: Square = .init(
            .{ .i = i_i, .j = j_i },
            .{ .i = i_i + offset_i, .j = j_i + square_length_i - 1 - offset_i },
            .{ .i = i_i + square_length_i - 1 - offset_i, .j = j_i - offset_i },
            .{ .i = i_i + square_length_i - 1, .j = j_i + square_length_i - 1 - 2 * offset_i },
        );
        if (isValidSquare(square, table)) {
            try list.append(allocator, square);
        }
    }
}

pub fn results(config: lib.Config) !struct { usize, usize } {
    const content = try lib.getFileContent(config, file_path);
    const n_rows = std.mem.countScalar(u8, content, '\n');

    var table: std.ArrayList([]const u8) = try .initCapacity(config.allocator, n_rows);
    defer table.deinit(config.allocator);

    var it = std.mem.tokenizeScalar(u8, content, '\n');
    while (it.next()) |line| {
        table.appendAssumeCapacity(line);
    }

    return .{ puzzle1(table.items), try puzzle2(table.items, config) };
}

pub fn puzzle2(table: [][]const u8, config: lib.Config) !usize {
    const n_rows = table.len;
    const n_cols = table[0].len;

    var square_size = @min(n_rows, n_cols);

    var number_squares: usize = 0;

    var square_list: std.ArrayList(Square) = try .initCapacity(config.allocator, 100);
    defer square_list.deinit(config.allocator);

    while (square_size > 1) : (square_size -= 1) {
        for (0..n_rows) |i| {
            for (0..n_cols) |j| {
                try getAllSquare(config.allocator, i, j, square_size, table, &square_list);
                defer square_list.clearRetainingCapacity();

                for (square_list.items) |square| {
                    if (checkTrees(table, square)) {
                        number_squares += 1;
                    }
                }
            }
        }
    }
    return number_squares;
}

pub fn puzzle1(table: [][]const u8) usize {
    const n_rows = table.len;
    const n_cols = table[0].len;

    var square_size = @min(n_rows, n_cols);

    var number_squares: usize = 0;

    while (square_size > 1) : (square_size -= 1) {
        for (0..n_rows - square_size + 1) |i| {
            for (0..n_cols - square_size + 1) |j| {
                const square = getSquare(i, j, square_size);
                if (checkTrees(table, square)) number_squares += 1;
            }
        }
    }
    return number_squares;
}
