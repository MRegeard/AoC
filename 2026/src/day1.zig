const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const lib = @import("aoclib");

const file_path = "../input/2026/day1.txt";

const SortCtx = struct {
    values: []const usize,

    pub fn lessThan(self: @This(), a_index: usize, b_index: usize) bool {
        return self.values[a_index] > self.values[b_index];
    }
};

pub fn results(config: lib.Config) !struct { u32, u32 } {
    const content = try lib.getFileContent(config, file_path);
    std.debug.assert(@mod(content.len, 4) == 0);

    var key_list = try std.ArrayList([]const u8).initCapacity(config.allocator, content.len / 4);
    defer key_list.deinit(config.allocator);

    var value_list = try std.ArrayList(usize).initCapacity(config.allocator, content.len / 4);
    defer value_list.deinit(config.allocator);

    var map = try std.StringArrayHashMapUnmanaged(usize).init(config.allocator, key_list.items, value_list.items);
    try map.ensureTotalCapacity(config.allocator, content.len / 4);

    var idx: usize = 0;
    while (idx < content.len) {
        const id = content[idx .. idx + 3];
        const gop = map.getOrPutAssumeCapacity(id);
        if (gop.found_existing) {
            gop.value_ptr.* += 1;
        } else {
            gop.value_ptr.* = 1;
        }
        idx += 4;
    }

    map.sort(SortCtx{ .values = map.values() });

    const map_count = map.count();
    const id1_1: u32 = try std.fmt.parseInt(u32, map.keys()[0], 10);
    const id1_2: u32 = try std.fmt.parseInt(u32, map.keys()[1], 10);
    const id1_3: u32 = try std.fmt.parseInt(u32, map.keys()[2], 10);

    const p1 = id1_1 * id1_2 * id1_3;

    const id2_1: u32 = try std.fmt.parseInt(u32, map.keys()[map_count - 1], 10);
    const id2_2: u32 = try std.fmt.parseInt(u32, map.keys()[map_count - 2], 10);
    const id2_3: u32 = try std.fmt.parseInt(u32, map.keys()[map_count - 3], 10);

    const p2 = id2_1 * id2_2 * id2_3;

    return .{ p1, p2 };
}
