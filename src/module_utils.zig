const std = @import("std");
const win = std.os.windows;
const win_extern = @import("win_extern.zig");

pub fn getCurrentModule() !win.HMODULE {
    var module: win.HMODULE = undefined;

    const result = win_extern.GetModuleHandleExA(
        win_extern.GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | win_extern.GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
        @ptrCast(&getCurrentModule),
        &module,
    );
    if (result == 0) return error.ModuleNotFound;

    return module;
}

pub fn getModulePath(module: ?win.HMODULE, alloc: std.mem.Allocator) ![]const u8 {
    var buf: [win.MAX_PATH]win.WCHAR = undefined;

    const len = win_extern.GetModuleFileNameW(module, buf[0..].ptr, @intCast(buf.len));
    if (len == 0) return error.EmptyModuleFilename;
    if (len >= buf.len) return error.ModuleFilenameTooLong;

    const path = try std.unicode.utf16LeToUtf8Alloc(alloc, buf[0..len]);
    return path;
}

pub fn getDllPath(alloc: std.mem.Allocator) ![]const u8 {
    const module = try getCurrentModule();
    return getModulePath(module, alloc);
}

pub fn getExePath(alloc: std.mem.Allocator) ![]const u8 {
    return getModulePath(null, alloc);
}

pub fn getParentPath(alloc: std.mem.Allocator) ![]const u8 {
    const exePath = try getExePath(alloc);
    defer alloc.free(exePath);

    const parent = std.Io.Dir.path.dirname(exePath) orelse error.InvalidParentPath;
    return try alloc.dupe(u8, parent);
}
