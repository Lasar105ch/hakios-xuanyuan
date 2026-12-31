# Build from source

This guide builds the HakiOS kernel, userland image, and XNU loader source in this repository. The project is still an experimental bring-up; a successful build does not mean the phone boot image is complete or the system is fast.

## What is and is not included

The repository contains the HakiOS/XNU source, patches, userland, payload packer, and XNULOADER source. It does not contain Apple's IPSW or proprietary iOS files, a device firmware dump, a prebuilt toolchain, or a finished phone image. Supply those inputs locally.

The UEFI platform project is maintained separately in [MuSilicium-Xuanyuan](https://github.com/Lasar105ch/MuSilicium-Xuanyuan). That repository currently documents the standard image as reaching its UEFI menu and the XNULOADER image as work in progress. The HakiOS checkout therefore does not yet produce a complete, reproducible phone boot image by itself.

## 1. Prepare a Linux build host

Use 64-bit Ubuntu 24.04, including Ubuntu under WSL2. The build scripts expect GNU command-line tools.

~~~bash
sudo apt update
sudo apt install -y \
  build-essential git curl ca-certificates pkg-config \
  clang lld llvm-18 llvm-18-tools flex bison m4 perl \
  python3 python3-venv autoconf automake make ninja-build \
  tar xz-utils libssl-dev zlib1g-dev
~~~

Clone the project and enter its directory:

~~~bash
git clone https://github.com/Lasar105ch/hakios-xuanyuan.git
cd hakios-xuanyuan
~~~

Install Theos with its Linux iPhone cross-toolchain and the iPhoneOS 16.5 SDK. Follow the [Theos installation guide](https://theos.dev/docs/installation) and use the [Theos SDK collection](https://github.com/theos/sdks). The build expects these paths:

- toolchain linker: toolchains/theos/toolchain/linux/iphone/bin/ld
- SDK headers: toolchains/theos/sdks/iPhoneOS16.5.sdk/usr/include

Set THEOS to the directory where you installed Theos. If you used the path above:

~~~bash
export THEOS="$PWD/toolchains/theos"
export XNU_ARCH=arm64e
export JOBS="$(nproc)"
~~~

## 2. Provide the matching iOS donor files

Prepare a local, untracked ios26 directory from an authorized iOS 26.6.2 (23G90) donor filesystem. The userland build reads the extracted root filesystem, cryptexes, system manifest, and the arm64e dyld shared cache. Set the environment explicitly:

~~~bash
export IOS="$PWD/ios26"
export CACHE="$IOS/cryptex/System/Library/Caches/com.apple.dyld"
~~~

This repository does not include an IPSW extraction/decryption workflow or Apple system files. Keep those files local; do not add them to Git. The script will stop with a missing-input error if the tree or required files are absent.

## 3. Build the kernel

The helper makes an isolated copy of the tracked XNU tree, fetches the pinned open-source build dependencies, builds the kernel, and applies the verified copyio relocation fix:

~~~bash
export XNU_SRC="$PWD/xnu-src/isolated/xnu-xnu-12377.121.6"
export OUT="$PWD/out"
bash docs/xuanyuan/tools/rebuild-verified-kernel.sh
~~~

The resulting kernel is out/kernel-build/mach.xuanyuan.copyio-fixed. The helper prints the output path when it finishes.

## 4. Build the iOS userland and GL path

Make sure ldid is installed and available on PATH. Then build the v64-style GLES userland:

~~~bash
GL=1 REST=1 bash docs/xuanyuan/tools/build-ios26-userland.sh
~~~

The build uses the pinned Mesa 25.0.7 path by default and produces userland/userland/root.apfs. Depending on the supplied donor files, it may also build system.apfs. This is the known GL build path, not a fix for the severe lag reported on the phone. The separate Mesa 26.2.5 work is still an unverified experiment.

## 5. Build the loader and packer inputs

Build the AArch64 UEFI loader with the Xuanyuan reserved payload region:

~~~bash
cd base/xnuloader
PAYLOAD_BASE=0xA8000000 PAYLOAD_MAX_SIZE=0x10000000 ./build.sh
cd ../..
~~~

The source output is base/xnuloader/loader.efi. The packer accepts named input files; inspect its options with:

~~~bash
python3 base/xnuloader/mkpayload.py --help
~~~

A packed XNUP payload is not a complete fastboot boot image. The loader still needs to be integrated into the companion Xuanyuan UEFI build, and its payload address and size must match that UEFI memory map. Do not use a flash command for this bring-up; the previously tested path used RAM-staged booting.

## Build outputs

Generated output, toolchains, donor files, firmware, and payloads are ignored by Git. Keep source changes and build products separate when preparing a contribution.