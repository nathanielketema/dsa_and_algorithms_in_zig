const std = @import("std");
const assert = std.debug.assert;
const testing = std.testing;

const Error = error{TypeNotSupported};

pub fn linear_search_iterative(comptime T: type, haystack: []const T, needle: T) !?usize {
    switch (@typeInfo(T)) {
        .comptime_float, .comptime_int, .float, .int => {},
        else => return Error.TypeNotSupported,
    }

    for (haystack, 0..) |item, index| {
        if (item == needle) return index;
    }
    return null;
}

pub fn linear_search_recursive(comptime T: type, haystack: []const T, needle: T) !?usize {
    switch (@typeInfo(T)) {
        .comptime_float, .comptime_int, .float, .int => {},
        else => return Error.TypeNotSupported,
    }
    return linear_search_recursive_helper(T, haystack, needle, 0);
}

fn linear_search_recursive_helper(comptime T: type, haystack: []const T, needle: T, index: usize) ?usize {
    if (index >= haystack.len) return null;
    if (haystack[index] == needle) return index;

    return linear_search_recursive_helper(T, haystack, needle, index + 1);
}

test {
    const T = struct {
        pub fn check(comptime T: type, haystack: []const T, needle: T, want: ?usize) !void {
            const got_iteratively = try linear_search_iterative(T, haystack, needle);
            const got_recursively = try linear_search_recursive(T, haystack, needle);
            try testing.expectEqual(want, got_iteratively);
            try testing.expectEqual(want, got_recursively);
        }

        pub fn check_error(comptime T: type, haystack: []const T, needle: T, want: Error) !void {
            const got_iteratively = linear_search_iterative(T, haystack, needle);
            const got_recursively = linear_search_recursive(T, haystack, needle);
            try testing.expectError(want, got_iteratively);
            try testing.expectError(want, got_recursively);
        }
    };

    try T.check(u8, "Hello from zig!", 'z', 11);
    try T.check(u8, "Hello from zig!", 'b', null);
    try T.check(u8, &.{5}, 0, null);
    try T.check(u8, &.{ 2, 7, 2, 1, 6 }, 9, null);
    try T.check(u8, &.{}, 2, null);
    try T.check(f32, &.{ 1.23, 746, 2.1 }, 1.23, 0);

    try T.check_error(
        struct {
            name: []const u8,
            age: u8,
        },
        &.{},
        .{ .name = "bob", .age = 17 },
        Error.TypeNotSupported,
    );
}
