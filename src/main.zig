const std = @import("std");
const day1 = @import("days/day1.zig");

pub fn main() !void{
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator =  gpa.allocator();

    var args = std.process.args();
    _ = args.next();

    const day_arg = args.next() orelse {
        std.debug.print("usage: aoc <day> <part>\n", .{});
        return;
    };

    const part_arg = args.next() orelse {
        std.debug.print("usage: aoc <day> <part>\n", .{});
        return;
    };

    const day = try std.fmt.parseInt(u8, day_arg, 10);
    const part = try std.fmt.parseInt(u8, part_arg, 10);

    switch (day) {
        1 => try day1.run(allocator, part),
        else => std.debug.print("Day {d} not implemented yet\n", .{day}),
    }
}
