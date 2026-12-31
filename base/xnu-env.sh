# source this (from bash) before building XNU on Linux
# Everything is found relative to this file. THEOS (default toolchains/theos) provides the cctools and the
# iOS SDK; XNU_SRC defaults to the isolated xnu-12377 tree used by this port.
DARWIN_REDWOOD=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
export DARWIN_REDWOOD
export THEOS=${THEOS:-$DARWIN_REDWOOD/toolchains/theos}
export XNU_SRC=${XNU_SRC:-$DARWIN_REDWOOD/xnu-src/isolated/xnu-xnu-12377.121.6}
export XNUDEPS=$DARWIN_REDWOOD/base/xnu-deps
export PATH=$XNUDEPS/host/bin:$PATH
export XNU_SDK_PATH=${XNU_SDK_PATH:-$XNUDEPS/sdk/iPhoneOS16.5.xnu.sdk}
export XNU_SDK_VERSION=${XNU_SDK_VERSION:-16.5}
export RC_DARWIN_KERNEL_VERSION=${RC_DARWIN_KERNEL_VERSION:-12377.121.6}
export XNU_PLATFORM_PATH=${XNU_PLATFORM_PATH:-$XNUDEPS/sdk/Platforms/iPhoneOS.platform}
# The architecture of the kernel and of everything linked into it: arm64, or arm64e for the pointer
# authentication work (docs/ARM64E.md). One board configuration serves both.
export XNU_ARCH=${XNU_ARCH:-arm64e}
# On macOS the cctools, mig, unifdef and csh come from Xcode and the system instead of theos and
# sources built here; the scripts look at this to choose.
if [ "$(uname -s)" = Darwin ]; then
 export XNU_HOST_DARWIN=1
fi
