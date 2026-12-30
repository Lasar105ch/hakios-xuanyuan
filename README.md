# HakiOS on Xiaomi 15 Ultra

An evidence-led porting effort to boot an iOS 26 donor userland on the Xiaomi 15 Ultra (`xuanyuan`, SM8750). This repository records verified results, implementation notes, and unresolved compatibility gates.

> **Project status: research prototype.** SpringBoard and a limited UI have booted, but the system is not feature-complete or suitable for daily use.

## Status summary

| Area | Status | Evidence and limits |
|---|---|---|
| Boot and SpringBoard | **Partial success** | iOS 26.6.2 (23G90, iPhone18,1 donor) reached Settings and SpringBoard on the Xiaomi 15 Ultra through Silicium/XNULOADER using RAM-staged images. |
| Wallpaper | **Gradient verified** | A native GradientPoster configuration rendered on Home and Lock screens. The user-supplied cat photo has not yet been integrated as an image-backed poster. |
| Responsiveness | **Not usable yet** | Severe lag remains. Recorded frame windows vary widely; reduced render scale helped slightly but produced a status-bar mismatch. |
| GPU acceleration | **In progress** | Adreno 830 GPU power, GMU firmware, SMMU mapping, and GMU message queues have passed staged bring-up. UI command submission and accelerated rendering are not verified. |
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
- The GPU has not yet been connected to a verified interactive rendering path. GPU initialization success alone is not evidence of UI acceleration.

## Active work

1. Add the private user image through a supported image-backed PosterBoard configuration and verify both Home and Lock screens.
2. Complete a GPU command-submission and userland rendering path, then compare frame times against the stable software-rendering baseline.
3. Identify why only two Home Screen apps are visible by checking installed bundles, icon metadata, and LaunchServices state.
4. Restore the Lock Screen clock and physical display wake.
5. Replace the secure-indicator exception guard with valid indicator registration if the guest can support it.

## Technical reports

- [Engineering findings and evidence register](docs/engineering-findings.md)
- [Performance investigation](docs/performance.md)
- [Wallpaper integration](docs/wallpaper.md)
- [v47 secure-indicator guard source](userland/secureindicator_guard.m)

## Reproducibility and scope

Results are tied to the stated donor build and individual test candidates. A successful boot does not imply complete iOS compatibility. The repository does not contain the donor IPSW, extracted Apple binaries, full device logs, payload binaries, or the user's personal wallpaper image.

Device tests should preserve a known-good Android recovery path. Findings distinguish observed behavior from hypotheses; unverified fixes are labeled as such.