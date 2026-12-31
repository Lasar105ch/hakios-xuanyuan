#!/bin/bash
# Build the XNU loader as a freestanding AArch64 UEFI application.
set -e
cd "$(dirname "$0")"
PAYLOAD_BASE=${PAYLOAD_BASE:-0xA8000000}
PAYLOAD_MAX_SIZE=${PAYLOAD_MAX_SIZE:-0x10000000}
clang --target=aarch64-unknown-windows -ffreestanding -fno-builtin -fno-stack-protector -fshort-wchar \
  -mgeneral-regs-only -O1 -Wall -Wextra -Wno-unused-parameter \
  -DPAYLOAD_BASE=${PAYLOAD_BASE}ULL -DPAYLOAD_MAX_SIZE=${PAYLOAD_MAX_SIZE}ULL \
  -c loader.c -o loader.obj
# /base: UEFI loads an image at its preferred address when that is free. The PE default (0x140000000)
# is in the middle of the phone's largest block of RAM, which XNU needs in one piece.
lld-link /subsystem:efi_application /entry:efi_main /nodefaultlib /base:0xA1000000 /out:loader.efi loader.obj
ls -la loader.efi
