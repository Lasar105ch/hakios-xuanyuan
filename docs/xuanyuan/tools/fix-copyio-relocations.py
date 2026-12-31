#!/usr/bin/env python3
from pathlib import Path
import argparse
import hashlib
import json
import struct
import subprocess

ap = argparse.ArgumentParser(description="Reconstruct relative copyio relocations in the built XNU kernel")
ap.add_argument("--xnu-src", default=None)
ap.add_argument("--out", default=None)
ap.add_argument("--kernel", default=None)
args = ap.parse_args()

root = Path(args.xnu_src or __import__("os").environ.get("XNU_SRC", ""))
if not root:
    raise SystemExit("set XNU_SRC or pass --xnu-src")
out = Path(args.out or __import__("os").environ.get("OUT", root.parent.parent / "out"))
obj = root / "BUILD/obj/DEVELOPMENT_ARM64_BCM2837/osfmk/DEVELOPMENT/machine_routines_asm.o"
kern = Path(args.kernel) if args.kernel else root / "BUILD/obj/DEVELOPMENT_ARM64_BCM2837/mach.development.bcm2837.unstripped.noctf"
out.mkdir(parents=True, exist_ok=True)


def symbols(path):
    result = {}
    for line in subprocess.check_output(["llvm-nm-18", str(path)], text=True).splitlines():
        fields = line.split()
        if len(fields) == 3:
            try:
                result[fields[2]] = int(fields[0], 16)
            except ValueError:
                pass
    return result


def section(data, name):
    at = 32
    for _ in range(struct.unpack_from("<I", data, 16)[0]):
        cmd, size = struct.unpack_from("<II", data, at)
        if cmd == 25:
            for index in range(struct.unpack_from("<I", data, at + 64)[0]):
                current = at + 72 + index * 80
                if data[current:current + 16].split(b"\0")[0].decode() == name:
                    return struct.unpack_from("<QQI", data, current + 32)
        at += size
    raise ValueError(name)

ks = symbols(kern)
os = symbols(obj)
ob = obj.read_bytes()
kb = bytearray(kern.read_bytes())
_, _, off = section(ob, "__copyio_vectors")
ka, _, koff = section(kb, "__copyio_vectors")
base = ks["_copyio_recover_table"]
start = koff + base - ka
rel = subprocess.check_output(
    ["llvm-objdump-18", "--macho", "--reloc", str(obj)], text=True
).split("Relocation information (__TEXT,__copyio_vectors)")[1]
records = []
for line in rel.splitlines():
    fields = line.split()
    if len(fields) >= 8 and fields[5] == "UNSIGND":
        offset = int(fields[0], 16)
        name = fields[-1]
        addend = struct.unpack_from("<q", ob, off + offset)[0]
        target = ks[name] + addend
        value = target - base
        old = struct.unpack_from("<q", kb, start + offset)[0]
        struct.pack_into("<q", kb, start + offset, value)
        records.append({"offset": offset, "symbol": name, "addend": addend, "target": hex(target), "old": old, "new": value})

if len(records) != 45:
    raise SystemExit(f"expected 45 copyio relocations, found {len(records)}")
for index in range(15):
    begin, end, _ = struct.unpack_from("<qqq", kb, start + index * 24)
    if not (begin <= end and end - begin < 4096):
        raise SystemExit(f"invalid copyio range {index}: {begin}, {end}")

fixed = out / "mach.xuanyuan.copyio-fixed"
fixed.write_bytes(kb)
(out / "copyio-fix-records.json").write_text(json.dumps(records, indent=2))
print(f"45 relative relocations reconstructed; 15 ranges verified; {fixed} ({fixed.stat().st_size} bytes)")
print("copyout:", records[33:36])
