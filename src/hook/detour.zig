const std = @import("std");
const mh = @import("minhook");

pub fn new(
    addr: usize,
    detoured: *anyopaque,
    og: **anyopaque,
    comptime name: []const u8,
) !void {
    if (addr == 0) return error.NullPtrHook;

    var status: mh.MH_STATUS = mh.MH_OK;

    status = mh.MH_CreateHook(addr, detoured, og);
    if (status != mh.MH_OK) {
        const err = mh.MH_StatusToString(status);
        std.log.err("Failed to create hook {s}: {s}", .{ name, err });
        return error.CreateHookFailed;
    }

    status = mh.MH_EnableHook(addr);
    if (status != mh.MH_OK) {
        const err = mh.MH_StatusToString(status);
        std.log.err("Failed to enable hook {s}: {s}", .{ name, err });
        return error.EnableHookFailed;
    }

    std.log.debug("Created hook {s} at {any}", .{ name, addr });
}
