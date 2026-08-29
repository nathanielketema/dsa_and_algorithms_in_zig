const std = @import("std");
const assert = std.debug.assert;
const testing = std.testing;

/// O(n²) time complexity
pub fn insertion_sort(comptime T: type, xs: []T) void {
    if (xs.len <= 1) return;

    for (1..xs.len) |i| {
        const key = xs[i];
        var j = i;
        while (j > 0 and key < xs[j - 1]) {
            j -= 1;
            xs[j + 1] = xs[j];
        }
        xs[j] = key;
    }
}

test "example based" {
    {
        var xs = [_]u32{ 5, 7, 2, 9, 10, 14, 6, 18, 4, 16, 17, 1, 20, 3, 8, 19, 13, 15, 12, 11 };
        insertion_sort(u32, &xs);
        try testing.expectEqualSlices(
            u32,
            &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20 },
            &xs,
        );
    }

    {
        var xs = [_]u32{10};
        insertion_sort(u32, &xs);
        try testing.expectEqualSlices(u32, &.{10}, &xs);
    }

    {
        var xs = [_]u32{};
        insertion_sort(u32, &xs);
        try testing.expectEqualSlices(u32, &.{}, &xs);
    }
}

test "fuzzing u32" {
    try testing.fuzz({}, fuzz_test(u32).check, .{});
}

test "fuzzing i32" {
    try testing.fuzz({}, fuzz_test(i32).check, .{});
}

test "fuzzing f32" {
    try testing.fuzz({}, fuzz_test(f32).check, .{});
}

fn fuzz_test(comptime T: type) type {
    return struct {
        fn check(_: void, smith: *testing.Smith) !void {
            while (!smith.eos()) {
                const xs_len_max = 512;
                const count = smith.valueRangeAtMost(u16, 0, xs_len_max);
                var xs: [xs_len_max]T = undefined;
                for (0..count) |i| {
                    const rand = smith.value(T);
                    xs[i] = if (std.math.isNan(rand)) 0 else rand;
                }

                insertion_sort(T, xs[0..count]);

                if (count == 0) continue;
                for (0..count - 1) |i| {
                    try testing.expect(xs[i] <= xs[i + 1]);
                }
            }
        }
    };
}
