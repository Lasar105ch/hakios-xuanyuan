# HakiOS on Xiaomi 15 Ultra

HakiOS is an experimental iOS 26 bring-up on the Xiaomi 15 Ultra (xuanyuan, SM8750). This repository contains the project source and engineering evidence for the XNU kernel, userland, graphics path, and loader.

> **Status: research prototype.** The system has reached the HakiOS home screen on the device, but it remains unstable and very slow. It is not suitable for daily use.

## Current device status

| Area | Current finding |
|---|---|
| Boot and UI | iOS 26.6.2 (23G90, iPhone18,1 donor) reached SpringBoard and the HakiOS home screen using RAM-staged images. |
| Responsiveness | The latest reported v64 run was still very laggy, especially after opening an app. A previous measured candidate reached about 53 FPS in one five-second window, but that did not establish a lasting performance fix. |
| GPU | Partial rendering and Adreno initialization have been observed. The current GPU path is not fully validated, and the Mesa 26.2.5 build is not device-verified. |
| Apps and input | Photos and Settings were visible in the reported home screen. Physical-button behavior and the broader app set remain incomplete. |
| Stability | Reboots and crashes have occurred during earlier runs. No claim of long-term stability is made. |

These are observations from individual device runs, not a compatibility claim. More detail and the limits of each measurement are in the reports below.

## Device and donor

- **Target:** Xiaomi 15 Ultra (xuanyuan, Qualcomm SM8750).
- **Donor system:** iOS 26.6.2 build 23G90, identified as iPhone18,1.
- **Boot path:** Mu-Silicium/XNULOADER work in progress. Successful tests were RAM-staged; they did not write Android partitions.

The companion UEFI project is [MuSilicium-Xuanyuan](https://github.com/Lasar105ch/MuSilicium-Xuanyuan). Its README is the source of truth for UEFI build status and device-specific files.

## Build source

Start with the [build-from-source guide](docs/build-from-source.md). It covers the Linux build host, Theos/iPhoneOS SDK, local donor inputs, kernel build, userland build, and loader source.

A complete phone boot image is not yet reproducible from this repository alone. The UEFI integration is maintained in the companion repository and is still marked work in progress. Donor iOS files, vendor firmware, toolchains, and generated images are not committed.

## Engineering reports

- [Engineering findings and evidence register](docs/engineering-findings.md)
- [Performance investigation](docs/performance.md)
- [Wallpaper integration](docs/wallpaper.md)

## Donor-phone reference photos

These photos show the iPhone 17 Pro donor/reference phone and the cat wallpaper used during the project. They are **not** screenshots of HakiOS running on the Xiaomi 15 Ultra.

| Donor About screen | Donor lock screen |
|---|---|
| ![iPhone 17 Pro donor About screen showing iOS 26.6.2](docs/evidence/donor-about-ios-26-6-2.jpg) | ![Donor lock screen with the cat wallpaper](docs/evidence/donor-lock-screen-cat-wallpaper.jpg) |

![Donor home screen with the cat wallpaper and Photos and Settings icons](docs/evidence/donor-home-screen-cat-wallpaper.jpg)

## Scope and licensing

The repository includes source and patches with multiple licenses. See [LICENSE](LICENSE), [LICENSES/](LICENSES/), and [NOTICE.md](NOTICE.md). Apple system binaries and proprietary device firmware are not included. The three donor-reference photos above are included by request.