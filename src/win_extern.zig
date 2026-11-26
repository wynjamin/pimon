const std = @import("std");
const win = std.os.windows;

pub const DLL_PROCESS_ATTACH: win.DWORD = 1;
pub const GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT: win.DWORD = 0x00000002;
pub const GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS: win.DWORD = 0x00000004;

pub extern "kernel32" fn GetModuleHandleExA(
    flags: win.DWORD,
    module_name_or_address: win.LPCSTR,
    module: *win.HMODULE,
) callconv(.winapi) win.BOOL;
pub extern "kernel32" fn DisableThreadLibraryCalls(hLibModule: win.HMODULE) callconv(.winapi) win.BOOL;
pub extern "kernel32" fn GetModuleFileNameW(
    hModule: ?win.HMODULE,
    lpFilename: [*]win.WCHAR,
    nSize: win.DWORD,
) callconv(.winapi) win.DWORD;
pub extern "kernel32" fn OutputDebugStringA(message: [*:0]const u8) callconv(.winapi) void;
