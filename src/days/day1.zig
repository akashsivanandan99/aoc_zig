const std = @import("std");
const builtin = @import("builtin");
const print = std.debug.print;
const mem = std.mem;

const Direction = enum(u1){left = 0, right = 1};


const Rotation = struct{
    direction: Direction,
    magnitude: i32,

    fn finalPosition(self: *const Rotation, initial_pos: u8) u8{
        const pos: i32 = initial_pos;
        const mag: i32 = self.magnitude;
        const raw_mag =  switch(self.direction){
            .left => pos - mag,
            .right => pos + mag,
        };

        const wrapped = @rem(raw_mag, 100);
        return @intCast(if (wrapped < 0) wrapped + 100 else wrapped);
    }
};

fn read_file(allocator: mem.Allocator, path: []const u8) ![]u8{
    return try std.fs.cwd().readFileAlloc(allocator, path, 1 << 26);
}

fn countCrossings(start: u8, dir: Direction, mag: i32) u32 {
    const s: i32 = start;

    const k0 = switch(dir){
        .right => @rem(100-s, 100),
        .left => @rem(s, 100),
    };

    const first = if (k0 == 0) 100 else k0;

    if (mag < first) return 0;

    return @intCast(1 + @divTrunc(mag - first, 100));
}


fn iterate_positions(input_str: []u8, part: u8) !u32{
    var curr_pos: u8 = 50;
    var pass: u32 = 0;
    var it = mem.splitScalar(u8, input_str, '\n');
    // splitting by lines
    while(it.next()) |line|{
        if (line.len == 0) continue;
        const dir = switch(line[0]){
            'L', 'l' => Direction.left,
            'R', 'r' => Direction.right,
            else => return error.InvalidDirection,
        };
        const raw = try std.fmt.parseInt(i32, line[1..], 10);
        const coords: i32 = raw;

        var rotation = Rotation{
            .direction = dir,
            .magnitude = coords,
        };

        if (part == 1){
            const crossings = countCrossings(curr_pos, dir, coords);
            pass += crossings;
        } else if (part == 2){
            if (curr_pos == 0){
                pass += 1;
            }
        }
        curr_pos = rotation.finalPosition(curr_pos);
    }
    return pass;
}


pub fn run(allocator: std.mem.Allocator, part: u8) !void {

    const input = try std.fs.cwd().readFileAlloc(
        allocator,
        "resources/puzzle_1.txt",
        1 << 26,
        );

    defer allocator.free(input);
    const password = try iterate_positions(input, part);
    print("Day 1 password: {d}\n", .{password});
}


// pub fn run() !void{
//     var gpa = std.heap.GeneralPurposeAllocator(.{}){};
//     const allocator = gpa.allocator();
//     const path = "resources/puzzle_1.txt";
//     const file_contents = try read_file(allocator, path);
//     defer allocator.free(file_contents);
//     const slice = file_contents[0..file_contents.len];
//     const password = try iterate_positions(slice);
//     print("password: {d}\n", .{password});
// }


