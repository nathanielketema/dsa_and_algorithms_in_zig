pub const bubble = @import("sort_bubble.zig").bubble_sort;
pub const insertion = @import("sort_insertion.zig").insertion_sort;
pub const selection = @import("sort_selection.zig").selection_sort;
pub const quick = @import("sort_quick.zig").quick_sort;

pub const merge = struct {
    pub const recursive = @import("sort_merge.zig").merge_sort_recursive;
    pub const iterative = @import("sort_merge.zig").merge_sort_iterative;
};

test {
    _ = bubble;
    _ = insertion;
    _ = selection;
    _ = quick;
    _ = merge.iterative;
    _ = merge.recursive;
}
