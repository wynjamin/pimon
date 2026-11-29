const std = @import("std");
const memscan = @import("memscan.zig");
const detour_mod = @import("../hook/detour.zig");

pub fn Pattern(comptime size: usize) type {
    const Data = struct {
        const Self = @This();

        bytes: [size]u8,
        mask: [size]u8,
        offset: usize,

        fn parse(hex: []const u8, offset: usize) !Self {
            var result: Self = .{
                .bytes = @splat(0),
                .mask = @splat(0),
                .offset = offset,
            };

            var upper_nibble = true;
            var index: usize = 0;

            for (hex) |char| {
                if (char == ' ' or
                    char == '\n' or
                    char == '\r' or
                    char == '}' or
                    char == 0) continue;

                if (char == '{') {
                    if (!upper_nibble) return error.InvalidPatternOffsetStart;

                    if (result.offset == std.math.maxInt(usize)) {
                        result.offset = index;
                    }
                    continue;
                }

                if (index >= size) {
                    std.log.err("too many pattern chars: char={c}, index={}, size={}, upper={}", .{
                        char, index, size, upper_nibble,
                    });
                    return error.InvalidPatternSize;
                }

                const maybe_nibble = charToNibble(char);
                const nibble = maybe_nibble orelse 0;
                const nibble_mask: u8 = if (maybe_nibble != null) 0xF else 0;

                if (upper_nibble) {
                    result.bytes[index] = nibble << 4;
                    result.mask[index] = nibble_mask << 4;
                    upper_nibble = false;
                } else {
                    result.bytes[index] |= nibble;
                    result.mask[index] |= nibble_mask;
                    index += 1;
                    upper_nibble = true;
                }
            }

            if (index != size or !upper_nibble) {
                std.log.err("too many pattern chars 2: index={}, size={}, upper={}", .{
                    index, size, upper_nibble,
                });
                return error.InvalidPatternSize;
            }

            if (result.offset == std.math.maxInt(usize)) {
                result.offset = 0;
            }

            return result;
        }
    };

    return struct {
        const Self = @This();

        name: []const u8,
        hex: []const u8,

        pub fn init(name: []const u8, hex: []const u8) Self {
            return .{
                .name = name,
                .hex = hex,
            };
        }

        pub fn sigscan(self: Self) !usize {
            return try self.sigscanWithOffset(std.math.maxInt(usize));
        }

        pub fn sigscanWithOffset(self: Self, offset: usize) !usize {
            const data = try Data.parse(self.hex, offset);
            const addr = try memscan.scan(&data.bytes, &data.mask, size);
            if (addr == 0) {
                std.log.err("Failed sigscan for {s}", .{self.name});
                return error.SigscanFailed;
            }
            const result = addr + data.offset;
            std.log.debug("scanned {s} addr: {}", .{ self.name, result });
        }

        pub fn detour(
            self: Self,
            detoured: *anyopaque,
            og: **anyopaque,
        ) !void {
            const addr = try self.sigscan();
            detour_mod.new(addr, detoured, og, self.name);
        }
    };
}

fn charToNibble(char: u8) ?u8 {
    if ('0' <= char and char <= '9') return char - '0';
    if ('A' <= char and char <= 'F') return char - 'A' + 0xA;
    if ('a' <= char and char <= 'f') return char - 'a' + 0xA;
    return null;
}
