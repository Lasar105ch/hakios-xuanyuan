# HakiOS on Xiaomi 15 Ultra (xuanyuan)

## Bring-up result: iOS 26.6.2 reaches SpringBoard

**Status:** partial UI boot confirmed on a Xiaomi 15 Ultra (xuanyuan / SM8750), using the iPhone 17 Pro donor build iOS 26.6.2 (23G90, iPhone18,1). The run used Silicium/XNULOADER and RAM-staged images; no phone partitions were flashed.

Settings → General → About rendered and reported **iOS 26.6.2** and **iPhone 17 Pro**. The user then reported that the visible app set was only Gallery and Settings, with a black wallpaper and very slow interaction. This proves SpringBoard can stay up; it does not mean the port is a complete or usable iOS install.

## What failed before v47

The earlier minimal root image did not include the normal launchd job plists needed to bring up the UI. Adding the donor boot jobs (21 jobs) plus the local `systemstatusd` job allowed `backboardd` and `SpringBoard` to launch.

That v46 boot then crash-looped SpringBoard. Its log contained:

```text
*** Terminating app due to uncaught exception 'CASecureIndicatorLayerInvalidName',
reason: 'Invalid indicator name Camera'
libc++abi: terminating due to uncaught exception of type NSException
```

The exception came from Core Animation's `-[CASecureIndicatorLayer _copyRenderLayer:layerFlags:commitFlags:]` path during SpringBoard's first display transaction. This matches a documented HakiOS iOS 26 bring-up case: an iPhone18,1 identity requests the Camera secure indicator, but the boot has no ExclaveOS cryptex to provide it. A separate measured virtual-display bring-up found the same invalid-name exception when no secure-indicator slots were registered. See [HakiOS's Darwin 26 notes](https://github.com/oosexgang/hakios-xnu-kernel/blob/common/Documentation/darwin26-boot.md) and [the measured guard result](https://lakr233.github.io/vphone-cli/research/Guest/iphone_duo_bringup/fold-guard.html).

## v47 workaround and validation

v47 adds a small Objective-C guard dylib to SpringBoard's injected libraries. It swizzles only `CASecureIndicatorLayer._copyRenderLayer:layerFlags:commitFlags:`, calls the original implementation, catches its Objective-C exception when the virtual display cannot render the secure indicator, logs the skip, and returns `NULL` for that layer. The rest of the Core Animation transaction can continue.

The v47 confirm log showed:

- `secure-indicator exception guard installed`
- six `skipped unavailable secure-indicator render layer` messages
- BackBoard connecting SpringBoard and sending `systemShellDidFinishLaunching`
- no SpringBoard SIGABRT in the captured run; XNULOADER still reported `result: running 0 0`

The framebuffer capture showed the Settings About page with iOS 26.6.2 and iPhone 17 Pro. The exact implementation used in the passing payload is published at [userland/secureindicator_guard.m](userland/secureindicator_guard.m); the payload and donor firmware are intentionally not included here.

**Security limitation:** this workaround drops secure-indicator render layers that throw. The camera/microphone privacy indicator may not be visible in this guest. It is a bring-up workaround, not a daily-driver configuration.

## Current visible limitations

### Black wallpaper

The v47 boot arguments include `sb_wallpaper=0`. The SpringBoard injection explicitly checks this flag and skips `+[SBSUIWallpaperService restoreDefaultWallpaper]`. This is the known direct reason wallpaper restoration was disabled for this run. The next wallpaper trial is to remove or change that argument and check whether the default wallpaper service works without reintroducing a crash.

### Very slow UI

The boot arguments cap the guest at `cpus=4`. They include `gl=1`, but the v47 `/redwood/lib` overlay does not contain `libredwood-gl.dylib` or its companion AIR library, so the OpenGL injection cannot load. The run also does not request `gpu=1` or Metal. CPU-limited software rendering is therefore the leading explanation for the lag; performance has not yet been measured.

### Only Gallery and Settings visible

This is the user's observation from the current Home Screen. The cause is not yet isolated. SpringBoard's log has many failed lookups for services not included or not running (including network, carrier, and media services); these show that the guest userland is incomplete, but they do not by themselves explain the two-icon app list. Next, compare the packaged application bundles, icon metadata, and required launchd jobs against the donor.

## Next work

1. Inventory the donor app bundles and v47's mounted system image to explain the limited app list.
2. Try wallpaper restoration with `sb_wallpaper` enabled.
3. Bring up a supported GPU/OpenGL path or revise the CPU configuration, then measure frame times.
4. Replace the exception catch with real secure-indicator registration if the virtual display path can support it.

No firmware, extracted Apple binaries, full boot logs, or unique handset identifiers are included in this repository.
