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

pub fn puzzle2(content: []const u8) usize {
    var counts: [color_sequence.len]usize = @splat(0);
    for (content) |b| {
        if (b == '\n') break;
        counts[colorIndex(b)] += 1;
    }
    var color_ring = Ring{};

    var distance: usize = 0;

    for (optimal_sequence) |color| {
        const count = counts[colorIndex(color)];
        if (count == 0) continue;
        distance += color_ring.step(color) + color_sequence.len * (count - 1);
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
