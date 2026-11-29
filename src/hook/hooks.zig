const std = @import("std");
const Pattern = @import("../mem/pattern.zig").Pattern;
const mh = @import("minhook");

const process_event_sig: Pattern(45) = .init("process_event",
    \\55
    \\8B EC
    \\6A FF
    \\68 ????????
    \\64 A1 ????????
    \\50
    \\83 EC 50
    \\A1 ????????
    \\33 C5
    \\89 45 ??
    \\53
    \\56
    \\57
    \\50
    \\8D 45 ??
    \\64 A3 ????????
    \\8B F1
);

pub fn init() !void {
    if (mh.MH_Initialize() != mh.MH_OK)
        return error.MinhookInitFailed;

    const addr = try process_event_sig.sigscan();
    std.log.info("process event: {any}", .{addr});
}

fn process_event_hook(
    obj: *anyopaque,
    edx: *void,
    func: *anyopaque,
    params: *void,
    n: *void,
) callconv(.x86_fastcall) void {
    _ = obj;
    _ = edx;
    _ = func;
    _ = params;
    _ = n;
}
