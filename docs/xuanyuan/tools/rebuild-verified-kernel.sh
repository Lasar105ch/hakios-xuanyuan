#!/usr/bin/env bash
set -euo pipefail
R=$(cd "$(dirname "$0")/../../.." && pwd)
export THEOS=${THEOS:-$R/toolchains/theos}
export XNU_ARCH=${XNU_ARCH:-arm64e}
export XNU_SRC=${XNU_SRC:-$R/xnu-src/isolated/xnu-xnu-12377.121.6}
export RC_DARWIN_KERNEL_VERSION=${RC_DARWIN_KERNEL_VERSION:-12377.121.6}
OUT=${OUT:-$R/out}
JOBS=${JOBS:-$(nproc)}
mkdir -p "$OUT/kernel-build"

"$R/docs/xuanyuan/tools/make-isolated-tree.sh"
"$R/base/xnu-deps/setup.sh" --stage1
"$R/base/xnu-deps/setup.sh" --stage2
"$R/base/xnu-build.sh" -j"$JOBS" -k
python3 "$R/docs/xuanyuan/tools/fix-copyio-relocations.py" \
  --xnu-src "$XNU_SRC" --out "$OUT/kernel-build"

printf 'Kernel ready: %s\n' "$OUT/kernel-build/mach.xuanyuan.copyio-fixed"
printf '%s\n' 'No phone command or partition write was run.'
