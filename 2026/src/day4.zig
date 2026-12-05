const std = @import("std");
const lib = @import("aoclib");

const file_path = "../input/2026/day4.txt";

const test_content =
    \\rgbrgbrgbr
    \\?rv
    \\o??v???y
    \\??bg?v??
    \\??b?????
    \\???
    \\
;

pub fn results(config: lib.Config) !struct { usize, usize } {
    const content = try lib.getFileContent(config, file_path);
    const n_line = std.mem.countScalar(u8, content, '\n');

    std.debug.print("N: {d}\n", .{content.len - n_line});

    var list: std.ArrayList(u8) = try .initCapacity(config.allocator, content.len - n_line + 1);
    defer list.deinit(config.allocator);

    var it = std.mem.tokenizeScalar(u8, content, '\n');
    while (it.next()) |line| {
        list.appendSliceAssumeCapacity(line);
    }

    std.debug.print("list size: {d}\n", .{list.items.len});

    return .{ try puzzle1(content), try puzzle2(list.items) };
}

fn processBarcode(barcode: []const u8) !usize {
    const size = barcode.len;
    period_loop: for (1..size + 1) |period| {
        const n_rows = try std.math.divCeil(usize, size, period);
        col_loop: for (0..period) |col| {
            var char: ?u8 = null;
            for (0..n_rows) |idx| {
                const index = col + period * idx;
                if (index >= barcode.len) continue :col_loop;
                const c = barcode[col + period * idx];
                if (c != '?') {
                    if (char) |ch| {
                        if (c != ch) {
                            continue :period_loop;
                        }
                    } else char = c;
                }
            }
        }
        return period;
    }
    unreachable;
}

pub fn puzzle2(content: []const u8) !usize {
    return try processBarcode(content);
}

pub fn puzzle1(content: []const u8) !usize {
    var it = std.mem.tokenizeScalar(u8, content, '\n');

    var instructions: usize = 0;
    while (it.next()) |barcode| {
        instructions += try processBarcode(barcode);
    }
    return instructions;
}
