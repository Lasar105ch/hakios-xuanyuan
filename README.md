# HakiOS on Xiaomi 15 Ultra

An evidence-led porting effort to boot an iOS 26 donor userland on the Xiaomi 15 Ultra (`xuanyuan`, SM8750). This repository records verified results, implementation notes, and unresolved compatibility gates.

> **Project status: research prototype.** SpringBoard and a limited UI have booted, but the system is not feature-complete or suitable for daily use.

## Status summary

| Area | Status | Evidence and limits |
|---|---|---|
| Boot and SpringBoard | **Partial success** | iOS 26.6.2 (23G90, iPhone18,1 donor) reached Settings and SpringBoard on the Xiaomi 15 Ultra through Silicium/XNULOADER using RAM-staged images. |
| Wallpaper | **Gradient verified; private photo candidate built** | The native GradientPoster configuration rendered on Home and Lock screens. A separate local image-layer candidate now stages the user photo in the RAM root; device rendering is unverified and it is not a native PosterBoard provider. |
| Responsiveness | **53 FPS candidate measured; current rebuild not boot-ready** | The v47 GL/scanout run degraded across three later 5-second windows (about 36, 10, and 5 FPS). A separate Metal plus refresh-paced candidate logged about 53 FPS over 5 seconds. A local Mesa 26.2.5 compiler rebuild now links without unresolved Mesa/NIR symbols, but its companion Metal bundle still has an empty optional shader fallback. No new device test has been run. |
| GPU acceleration | **Earlier partial rendering verified; rebuild gated** | An earlier RedwoodMetal candidate created an Adreno 830 device and CoreAnimation rendered the native Glass clock. The latest local compiler build has 44 `rwa_*` exports and no unresolved Mesa/NIR symbols, but its RedwoodMetal companion was compiled with a zero-length `rw_null_air` fallback and has not been run on-device. |
| Apps and services | **Incomplete** | The visible Home Screen has been reported with only two apps. The exact cause has not been isolated. |
| Input and display wake | **Incomplete** | Touch has worked in measured runs. Physical power/wake and the Lock Screen clock remain unresolved. |
| Secure indicators | **Workaround with limitation** | The v47 guard prevents a SpringBoard exception by dropping unsupported secure-indicator layers. Camera/microphone indicators may therefore be absent. |

## Device and donor

- **Target:** Xiaomi 15 Ultra (`xuanyuan`, SM8750).
- **Donor:** iPhone 17 Pro identity, iOS 26.6.2 build 23G90 (`iPhone18,1`).
- **Boot path:** Silicium/XNULOADER; successful tests staged images in memory and did not write Android partitions.

## Findings

- A v46 SpringBoard crash was caused by `CASecureIndicatorLayerInvalidName` for the Camera indicator. The published v47 guard contains that exception in the measured run; it is a compatibility workaround with a privacy-indicator cost.
- The first black-wallpaper run explicitly used `sb_wallpaper=0`. Later PosterBoard work registered the real GradientPoster extension, created a native configuration, and committed a LockScreen role update. The unsupported Ambient/StandBy role had to be excluded because its finalization rolled back the valid LockScreen update.
- `CA_DISABLE_ASYNCHRONOUS=1` avoided a tested `CA::OGL push_surface` abort and black spinner in one interaction run. It did not eliminate lag or establish long-run stability.
- Render scale 2 reduced the internal pixel count by 55.6% and slightly reduced perceived lag, but iOS selected no matching status-bar visual provider. Scale 3 remains the baseline.
- The v47 GL/scanout capture recorded 185 frames in 5031 ms (about 36 FPS), then 53 in 5168 ms (about 10 FPS), then 30 in 5006 ms (about 5 FPS). The capture also recorded frames as long as 77–84 ms. The windows are separate observations, not a controlled average.
- A later RedwoodMetal candidate compiled CoreAnimation pipelines and rendered the native Glass clock. The first 51–60 FPS scanout candidate still tore; the later beat-paced configuration (six CPUs, four copy threads, `dadascan` off) logged 269 frames in 5008 ms, about 53 FPS, with 7.3–8.6 ms scaling. Some layers remain on CPU fallback, so this is a measured candidate rather than a completed performance fix.
- A local arm64e Mesa 26.2.5 rebuild now produces a 16,850,480-byte `libredwoodair.dylib` with 44 `rwa_*` exports and no unresolved internal Mesa/NIR/Freedreno/RWA symbols. The associated `RedwoodMetal` bundle was built with a zero-length optional `rw_null_air` header; the source rejects a zero-length fragment. This is build evidence only, not a device-tested renderer.
- The local v15 donor system tree contains QuartzCore `default.metallib` (9,009,456 bytes), correcting the earlier assumption that this resource was absent from that tree. Its `System/Library/Extensions/RedwoodMetal.bundle` symlink is missing. This is a separate system image and does not establish what is present on the currently booted phone.

## Active work

1. Boot and inspect the private image-layer candidate on Home and Lock screens; keep native image-backed PosterBoard support as a separate compatibility task.
2. Replace the empty generic-shader fallback or explicitly test a mode that avoids it, add the RedwoodMetal system-extension link, then package the measured Metal/beat-paced configuration and repeat equivalent Home and Settings interactions.
3. Identify why only two Home Screen apps are visible by checking installed bundles, icon metadata, and LaunchServices state.
4. Restore the Lock Screen clock and physical display wake.
5. Replace the secure-indicator exception guard with valid indicator registration if the guest can support it.

## Technical reports

- [Engineering findings and evidence register](docs/engineering-findings.md)
- [Performance investigation](docs/performance.md)
- [Wallpaper integration](docs/wallpaper.md)
- [v47 secure-indicator guard source](userland/secureindicator_guard.m)

## Reproducibility and scope

Results are tied to the stated donor build and individual test candidates. A successful boot does not imply complete iOS compatibility. The repository does not contain the donor IPSW, extracted Apple binaries, full device logs, payload binaries, or the user's personal wallpaper image. The measured Metal/beat-paced payload is also not included; its boot arguments and device measurements are recorded in the performance report.

Device tests should preserve a known-good Android recovery path. Findings distinguish observed behavior from hypotheses; unverified fixes are labeled as such.