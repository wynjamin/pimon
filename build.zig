const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .x86,
        .os_tag = .windows,
        .abi = .gnu,
    });
    const optimize = b.standardOptimizeOption(.{});

    const minhook = buildMinhook(b, target, optimize);
    const mod = b.createModule(.{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{
            .{ .name = "minhook", .module = minhook },
        },
    });

    const dll = b.addLibrary(.{
        .name = "pimon",
        .linkage = .dynamic,
        .root_module = mod,
    });

    b.installArtifact(dll);
}

fn buildMinhook(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.Optimize) *std.Build.Module {
    const lib = b.addLibrary(.{
        .name = "minhook",
        .linkage = .static,
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    lib.root_module.addCSourceFiles(.{
        .root = b.path("minhook"),
        .files = &.{
            "src/buffer.c",
            "src/hook.c",
            "src/trampoline.c",
            "src/hde/hde32.c",
        },
    });
    lib.root_module.addIncludePath(b.path("minhook/include"));

    const translate = b.addTranslateC(.{
        .root_source_file = b.path("minhook/include/MinHook.h"),
        .target = target,
        .optimize = optimize,
    });
    const mod = translate.createModule();
    mod.linkLibrary(lib);

    return mod;
}
