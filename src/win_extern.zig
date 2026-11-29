const std = @import("std");
const win = std.os.windows;

pub const DLL_PROCESS_ATTACH: win.DWORD = 1;
pub const GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT: win.DWORD = 0x00000002;
pub const GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS: win.DWORD = 0x00000004;

pub const MEMORY_BASIC_INFORMATION = extern struct {
    BaseAddress: win.PVOID,
    AllocationBase: win.PVOID,
    AllocationProtect: win.DWORD,
    PartitionId: win.WORD,
    RegionSize: win.SIZE_T,
    State: win.DWORD,
    Protect: win.DWORD,
    Type: win.DWORD,
};
pub const IMAGE_DOS_HEADER = extern struct {
    e_magic: u16,
    e_cblp: u16,
    e_cp: u16,
    e_crlc: u16,
    e_cparhdr: u16,
    e_minalloc: u16,
    e_maxalloc: u16,
    e_ss: u16,
    e_sp: u16,
    e_csum: u16,
    e_ip: u16,
    e_cs: u16,
    e_lfarlc: u16,
    e_ovno: u16,
    e_res: [4]u16,
    e_oemid: u16,
    e_oeminfo: u16,
    e_res2: [10]u16,
    e_lfanew: i32,
};
pub const IMAGE_DATA_DIRECTORY = extern struct {
    VirtualAddress: u32,
    Size: u32,
};
pub const IMAGE_OPTIONAL_HEADER32 = extern struct {
    Magic: u16,
    MajorLinkerVersion: u8,
    MinorLinkerVersion: u8,
    SizeOfCode: u32,
    SizeOfInitializedData: u32,
    SizeOfUninitializedData: u32,
    AddressOfEntryPoint: u32,
    BaseOfCode: u32,
    BaseOfData: u32,
    ImageBase: u32,
    SectionAlignment: u32,
    FileAlignment: u32,
    MajorOperatingSystemVersion: u16,
    MinorOperatingSystemVersion: u16,
    MajorImageVersion: u16,
    MinorImageVersion: u16,
    MajorSubsystemVersion: u16,
    MinorSubsystemVersion: u16,
    Win32VersionValue: u32,
    SizeOfImage: u32,
    SizeOfHeaders: u32,
    CheckSum: u32,
    Subsystem: u16,
    DllCharacteristics: u16,
    SizeOfStackReserve: u32,
    SizeOfStackCommit: u32,
    SizeOfHeapReserve: u32,
    SizeOfHeapCommit: u32,
    LoaderFlags: u32,
    NumberOfRvaAndSizes: u32,
    DataDirectory: [16]IMAGE_DATA_DIRECTORY,
};
pub const IMAGE_FILE_HEADER = extern struct {
    Machine: u16,
    NumberOfSections: u16,
    TimeDateStamp: u32,
    PointerToSymbolTable: u32,
    NumberOfSymbols: u32,
    SizeOfOptionalHeader: u16,
    Characteristics: u16,
};
pub const IMAGE_NT_HEADERS32 = extern struct {
    Signature: win.DWORD,
    FileHeader: IMAGE_FILE_HEADER,
    OptionalHeader: IMAGE_OPTIONAL_HEADER32,
};

pub extern "kernel32" fn GetModuleHandleExA(
    flags: win.DWORD,
    module_name_or_address: win.LPCSTR,
    module: *win.HMODULE,
) callconv(.winapi) win.BOOL;
pub extern "kernel32" fn GetModuleHandleA(name: ?[*:0]const u8) callconv(.winapi) win.HMODULE;
pub extern "kernel32" fn DisableThreadLibraryCalls(hLibModule: win.HMODULE) callconv(.winapi) win.BOOL;
pub extern "kernel32" fn GetModuleFileNameW(
    hModule: ?win.HMODULE,
    lpFilename: [*]win.WCHAR,
    nSize: win.DWORD,
) callconv(.winapi) win.DWORD;
pub extern "kernel32" fn OutputDebugStringA(message: [*:0]const u8) callconv(.winapi) void;
pub extern "kernel32" fn VirtualQuery(
    address: win.LPCVOID,
    buffer: *MEMORY_BASIC_INFORMATION,
    length: win.SIZE_T,
) callconv(.winapi) win.SIZE_T;
