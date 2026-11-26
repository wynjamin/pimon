const std = @import("std");
const Io = std.Io;
const win = std.os.windows;
const win_extern = @import("win_extern.zig");
const module_utils = @import("module_utils.zig");
const mh = @import("minhook");

pub const std_options: std.Options = .{
    .logFn = struct {
        fn logFn(
            comptime level: std.log.Level,
            comptime scope: @EnumLiteral(),
            comptime format: []const u8,
            args: anytype,
        ) void {
            const alloc = std.heap.page_allocator;
            const formatted = alloc.printSentinel(
                "{s}({t}): " ++ format,
                .{
                    level.asText(),
                    scope,
                } ++ args,
                0,
            ) catch return;
            defer alloc.free(formatted);

            win_extern.OutputDebugStringA(formatted);

            std.log.defaultLog(level, scope, format, args);
        }
    }.logFn,
};

fn init() !void {
    const alloc = std.heap.page_allocator;

    const exe_path = try module_utils.getExePath(alloc);
    defer alloc.free(exe_path);
    if (!std.mem.endsWith(u8, exe_path, "Borderlands2.exe")) return;

    if (mh.MH_Initialize() != mh.MH_OK) return error.MinhookInitFailed;

    std.log.info("Hello from {s}", .{exe_path});
}

pub export fn DllMain(hmod: win.HMODULE, fdw_reason: win.DWORD, lp: win.LPVOID) callconv(.winapi) win.BOOL {
    _ = lp;

    switch (fdw_reason) {
        win_extern.DLL_PROCESS_ATTACH => {
            _ = win_extern.DisableThreadLibraryCalls(hmod);

            _ = std.Thread.spawn(.{}, init, .{}) catch |err| {
                std.log.err("Failed to spawn init thread: {}", .{err});
            };
        },
        else => {},
    }

    return .TRUE;
}
