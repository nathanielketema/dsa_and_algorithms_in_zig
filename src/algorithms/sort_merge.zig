const std = @import("std");
const assert = std.debug.assert;
const insertion_sort = @import("sort_insertion.zig").insertion_sort;
const testing = std.testing;
const Allocator = std.mem.Allocator;

pub fn merge_sort_iterative(comptime T: type, gpa: Allocator, xs: []T) !void {
    if (xs.len <= 1) return;

    const scratch = try gpa.alloc(T, xs.len);
    defer gpa.free(scratch);

    var width: usize = 1;
    while (width < xs.len) : (width *= 2) {
        const stride = 2 * width;
        var lo: usize = 0;
        while (lo < xs.len) : (lo += stride) {
            const mid = @min(lo + width, xs.len);
            const hi = @min(lo + stride, xs.len);

            const lhs = xs[lo..mid];
            const rhs = xs[mid..hi];

            if (rhs.len > 0) {
                merge(T, lhs, rhs, scratch[lo..hi], xs[lo..hi]);
            }
        }
    }
}

/// O(nlogn)
/// No need to free memory
pub fn merge_sort_recursive(comptime T: type, gpa: Allocator, xs: []T) !void {
    if (xs.len <= 1) return;

    const scratch = try gpa.alloc(T, xs.len);
    defer gpa.free(scratch);

    merge_sort_helper(T, xs, scratch);
}

fn merge_sort_helper(comptime T: type, xs: []T, scratch: []T) void {
    assert(xs.len == scratch.len);

    // Insertion sort for small arrays for efficiency
    if (xs.len < 16) {
        insertion_sort(T, xs);
        return;
    }

    const mid = @divFloor(xs.len, 2);
    const lhs = xs[0..mid];
    const rhs = xs[mid..];

    merge_sort_helper(T, lhs, scratch[0..mid]);
    merge_sort_helper(T, rhs, scratch[mid..]);
    merge(T, lhs, rhs, scratch, xs);
}

fn merge(comptime T: type, lhs: []T, rhs: []T, scratch: []T, xs_sorted: []T) void {
    assert(lhs.len + rhs.len == scratch.len);
    assert(xs_sorted.len == scratch.len);

    @memcpy(scratch[0..lhs.len], lhs);
    @memcpy(scratch[lhs.len..], rhs);

    var i: usize = 0;
    var j: usize = lhs.len;
    var k: usize = 0;

    while (i < lhs.len and j < scratch.len) : (k += 1) {
        if (scratch[i] <= scratch[j]) {
            xs_sorted[k] = scratch[i];
            i += 1;
        } else {
            xs_sorted[k] = scratch[j];
            j += 1;
        }
    }

    while (i < lhs.len) : (k += 1) {
        xs_sorted[k] = scratch[i];
        i += 1;
    }

    while (j < scratch.len) : (k += 1) {
        xs_sorted[k] = scratch[j];
        j += 1;
    }
}

test "example based" {
    // @breakpoint();
    const gpa = testing.allocator;
    {
        var xs = [_]u32{ 5, 7, 2, 9, 10, 14, 6, 18, 4, 16, 17, 1, 20, 3, 8, 19, 13, 15, 12, 11 };
        try merge_sort_recursive(u32, gpa, &xs);
        try testing.expectEqualSlices(
            u32,
            &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20 },
            &xs,
        );
    }

    {
        var xs = [_]u32{ 5, 7, 2, 9, 10, 14, 6, 18, 4, 16, 17, 1, 20, 3, 8, 19, 13, 15, 12, 11 };
        try merge_sort_iterative(u32, gpa, &xs);
        try testing.expectEqualSlices(
            u32,
            &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20 },
            &xs,
        );
    }

    {
        var xs = [_]u32{ 7, 2, 5, 4, 1 };
        try merge_sort_recursive(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{ 1, 2, 4, 5, 7 }, &xs);
    }

    {
        var xs = [_]u32{ 7, 2, 5, 4, 1 };
        try merge_sort_iterative(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{ 1, 2, 4, 5, 7 }, &xs);
    }

    {
        var xs = [_]u32{10};
        try merge_sort_recursive(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{10}, &xs);
    }

    {
        var xs = [_]u32{10};
        try merge_sort_iterative(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{10}, &xs);
    }

    {
        var xs = [_]u32{};
        try merge_sort_recursive(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{}, &xs);
    }

    {
        var xs = [_]u32{};
        try merge_sort_iterative(u32, gpa, &xs);
        try testing.expectEqualSlices(u32, &.{}, &xs);
    }
}

test "fuzzing u32" {
    const gpa = testing.allocator;
    try testing.fuzz({}, fuzz_test(u32, gpa).check, .{});
}

test "fuzzing i32" {
    const gpa = testing.allocator;
    try testing.fuzz({}, fuzz_test(i32, gpa).check, .{});
}

test "fuzzing f32" {
    const gpa = testing.allocator;
    try testing.fuzz({}, fuzz_test(f32, gpa).check, .{});
}

fn fuzz_test(comptime T: type, gpa: Allocator) type {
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

                if (count % 2 == 0) {
                    try merge_sort_recursive(T, gpa, xs[0..count]);
                } else try merge_sort_iterative(T, gpa, xs[0..count]);

                if (count == 0) continue;
                for (0..count - 1) |i| {
                    try testing.expect(xs[i] <= xs[i + 1]);
                }
            }
        }
    };
}
