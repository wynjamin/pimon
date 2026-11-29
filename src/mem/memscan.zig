const module_utils = @import("../module_utils.zig");

pub fn scan(bytes: []const u8, mask: []const u8, size: usize) !usize {
    const range = try module_utils.getCurrentModuleRange();
    return try scanWithRange(bytes, mask, size, range[0], range[1]);
}

pub fn scanWithRange(bytes: []const u8, mask: []const u8, patt_size: usize, start: usize, size: usize) !usize {
    if (patt_size == 0 or patt_size > size) return error.InvalidPatternSize;
    if (bytes.len < patt_size or mask.len < patt_size) return error.InvalidDataSize;

    const start_ptr: [*]const u8 = @ptrFromInt(start);

    for (0..size - patt_size) |i| {
        var found = true;

        for (0..patt_size) |j| {
            if ((start_ptr[i + j] & mask[j]) != bytes[j]) {
                found = false;
                break;
            }
        }

        if (found) return @intFromPtr(start_ptr + i);
    }

    return 0;
}
