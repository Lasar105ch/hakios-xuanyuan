#!/usr/bin/env bash
set -euo pipefail
R=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$R/userland/userland"
export THEOS=${THEOS:-$R/toolchains/theos}
export XNU_ARCH=${XNU_ARCH:-arm64e} ARCH=${ARCH:-arm64e}
export IOS=${IOS:-$R/ios26}
export CACHE=${CACHE:-$IOS/cryptex/System/Library/Caches/com.apple.dyld}
export LDID=${LDID:-$R/toolchains/ldid}
export BUILD_METAL_PLUGIN=${BUILD_METAL_PLUGIN:-0} RADIO=${RADIO:-0} METAL=${METAL:-0} REST=${REST:-1}
if [ -z "${USERLAND_EXTRA_CFLAGS:-}" ] && [ -f "$R/docs/xuanyuan/tools/userland-sdk-compat.h" ]; then
  export USERLAND_EXTRA_CFLAGS="-include $R/docs/xuanyuan/tools/userland-sdk-compat.h"
fi
exec bash build.sh
