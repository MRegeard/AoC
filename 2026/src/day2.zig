const std = @import("std");
const lib = @import("aoclib");

const file_path = "../input/2026/day2.txt";

const color_sequence = "roygbv";
const color_len = color_sequence.len;
const optimal_sequence = "rvbgyo";

fn colorIndex(b: u8) usize {
    return std.mem.findScalar(u8, color_sequence, b) orelse @panic("unexpected byte in input");
}

const Ring = struct {
    const Self = @This();

    seek: usize = 0,

    pub fn step(self: *Ring, color: u8) usize {
        const idx = colorIndex(color);
        const d = (idx + color_len - self.seek) % color_len;
        self.seek = idx;
        return if (d == 0) color_len else d;
    }
};

pub fn results(config: lib.Config) !struct { usize, usize } {
    const content = try lib.getFileContent(config, file_path);

    const p1 = puzzle1(content);
    const p2 = puzzle2(content);
    return .{ p1, p2 };
}

pub fn getFurtherColor(color_count: []usize) u8 {
    for (color_count[0..optimal_sequence.len], optimal_sequence) |*count, color| {
        if (count.* != 0) {
            count.* -= 1;
            return color;
        }
    }
    unreachable;
}

pub fn isAllZeros(color_count: [6]usize) bool {
    return std.mem.eql(usize, &color_count, &[6]usize{ 0, 0, 0, 0, 0, 0 });
}

pub fn puzzle2(content: []const u8) usize {
    var color_count: [6]usize = .{ 0, 0, 0, 0, 0, 0 };

    var color_ring = Ring{};

    for (content) |b| {
        switch (b) {
            'r' => color_count[0] += 1,
            'v' => color_count[1] += 1,
            'b' => color_count[2] += 1,
            'g' => color_count[3] += 1,
            'y' => color_count[4] += 1,
            'o' => color_count[5] += 1,
            '\n' => break,
            else => @panic("THIS SHOULD NOT BE POSSIBLE !"),
        }
    }

    var distance: usize = 0;
    while (!isAllZeros(color_count)) {
        const next_byte = getFurtherColor(&color_count);
        distance += color_ring.step(next_byte);
    }
    return distance;
}

pub fn puzzle1(content: []const u8) usize {
    var color_ring = Ring{};

    var distance: usize = 0;
    for (content) |b| {
        if (b == '\n') return distance;
        distance += color_ring.step(b);
    }
    unreachable;
}
