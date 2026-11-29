sig = """
    "55"              // push ebp
    "8B EC"           // mov ebp, esp
    "6A FF"           // push -01
    "68 ????????"     // push Borderlands2.exe+11107D8
    "64 A1 ????????"  // mov eax, fs:[00000000]
    "50"              // push eax
    "83 EC 50"        // sub esp, 50
    "A1 ????????"     // mov eax, [Borderlands2.g_LEngineDefaultPoolId+B2DC]
    "33 C5"           // xor eax,ebp
    "89 45 ??"        // mov [ebp-10], eax
    "53"              // push ebx
    "56"              // push esi
    "57"              // push edi
    "50"              // push eax
    "8D 45 ??"        // lea eax, [ebp-0C]
    "64 A3 ????????"  // mov fs:[00000000], eax
    "8B F1"           // mov esi, ecx
"""

for line in sig.split("\n"):
    line = line.strip()
    start = line.find('"')
    end = line.find('"', start + 1)
    if start == -1 or end == -1:
        continue

    print(f"\\\\{line[start + 1 : end]}")
