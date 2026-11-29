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

const ModuleRange = struct { usize, usize };
var cached_range: ?ModuleRange = null;

pub fn getCurrentModuleRange() !ModuleRange {
    if (cached_range) |range| return range;

    const exe_module = win_extern.GetModuleHandleA(null);

    var mem: win_extern.MEMORY_BASIC_INFORMATION = undefined;
    if (win_extern.VirtualQuery(exe_module, &mem, @sizeOf(@TypeOf(mem))) == 0)
        return error.FailedVirtualQuery;

    const alloc_base = @as(?win.PVOID, mem.AllocationBase) orelse return error.InvalidAllocBase;

    const dos_header: *const win_extern.IMAGE_DOS_HEADER = @ptrCast(@alignCast(alloc_base));
    if (dos_header.e_lfanew < 0) return error.InvalidDosHeader;

    const base: [*]const u8 = @ptrCast(alloc_base);
    const nt_offset: usize = @intCast(dos_header.e_lfanew);
    const nt_header: *const win_extern.IMAGE_NT_HEADERS32 = @ptrCast(@alignCast(base + nt_offset));

    const start = @intFromPtr(alloc_base);
    const length: usize = @intCast(nt_header.OptionalHeader.SizeOfImage);
    const result: ModuleRange = .{ start, length };

    const fmt_str = if (@sizeOf(usize) == 4) "{x:0>8}-{x:0>8}" else "{x:0>12}-{x:0>12}";
    std.log.debug("Executable memory range: " ++ fmt_str, .{ result[0], result[0] + result[1] });

    cached_range = result;
    return result;
}
