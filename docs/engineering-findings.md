# Engineering findings

## Scope

This report summarizes observed results from the iOS 26.6.2 (23G90, `iPhone18,1`) donor running on a Xiaomi 15 Ultra (`xuanyuan`, SM8750). Tests use Silicium/XNULOADER and RAM-staged system images. They do not establish a complete iOS installation.

## Evidence register

| Finding | Evidence | Confidence | Current interpretation |
|---|---|---:|---|
| SpringBoard can launch | Settings → General → About displayed iOS 26.6.2 and iPhone 17 Pro on the target. | Confirmed | The donor userland reaches a real SpringBoard UI on this hardware. |
| v46 SpringBoard crash | Log reports `CASecureIndicatorLayerInvalidName` with invalid indicator `Camera`. | Confirmed | Secure-indicator rendering is unsupported in the current virtual display configuration. |
| v47 guard permits launch | Guard installed; six invalid secure-indicator render layers were skipped; `systemShellDidFinishLaunching` was observed without a SpringBoard SIGABRT in the captured run. | Confirmed for that run | This contains the exception; it can suppress a privacy indicator and is not a complete secure-indicator implementation. |
| Native wallpaper path works | PosterBoard registered the real GradientPoster extension, created a poster configuration, accepted a LockScreen role update, and rendered a cyan-blue gradient on Home and Lock screens. | Confirmed for recorded candidates | Poster registration and role setup work when the unsupported Ambient role is excluded. |
| Custom photo wallpaper | A user-provided image and a 9:20 local derivative are available; the private v50 photo/control payload includes an image-backed SpringBoard layer. It has not been booted or visually checked on-device. | Open | The verified gradient result does not prove the new photo candidate displays correctly. The personal image remains private. |
| Home Screen app list is limited | User reports two visible apps; a later captured wallpaper run showed Photos and Settings. | Observed; cause open | Compare installed application bundles, icon metadata, and LaunchServices registration. |
| Asynchronous compositor failure | `CA::OGL push_surface` asserted on a missing transient surface and `backboardd` aborted in an earlier interaction run. | Confirmed for the affected run | The stack included asynchronous render/retain calls; this does not establish a kernel fault. |
| Async-rendering control | `CA_DISABLE_ASYNCHRONOUS=1` showed no matching abort in one captured Settings/Home interaction and avoided the observed spinner; lag remained. | Confirmed for one capture | Keep as the current interaction baseline, not as a general stability or performance fix. |
| Reduced render scale | Scale 2 changes internal output from 1125×2436 to 750×1624, a 55.6% pixel reduction. User perceived a small improvement; the status bar showed a provider-mismatch diagnostic. | Confirmed for one candidate | Scale 2 is a useful diagnostic, not an accepted default. |
| RedwoodMetal and CoreAnimation | An earlier candidate opened an Adreno 830 device, loaded AIR, compiled CoreAnimation pipelines, and rendered the native Glass clock. A new local full-system candidate adds the missing extension discovery link and pairs it with a `metal_generic=0` control payload. | Earlier rendering confirmed; new candidate host-built only | Some layers still use CPU fallback; one integrated run logged an `SBRendererService` abort. The new candidate has not been booted and has no device performance result. |

## Additional build and system-image findings

- The local arm64e Mesa 26.2.5 AIR build is 16,850,480 bytes and exports 44 `rwa_*` functions. Symbol inspection found no unresolved internal Mesa, NIR, Freedreno, or RWA symbols. `air_run` also compiles. Neither binary has been exercised on the phone in this continuation.
- The accompanying `RedwoodMetal` bundle and dylib were compiled using a 164-byte placeholder header whose `rw_null_air_len` is zero. The source checks the fallback fragment length and rejects zero bytes, so this bundle is not a validated renderer build.
- The original v15 donor system root contains QuartzCore `default.metallib` (9,009,456 bytes) but lacks `System/Library/Extensions/RedwoodMetal.bundle`.
- The complete candidate system image, `system-v51-complete.apfs`, was rebuilt from the intact donor archive and its manifest. The APFS builder reported 62,060 files, 24,674 directories, 799 symbolic links, and 1,231,803 data blocks. The candidate adds `System/Library/Extensions/RedwoodMetal.bundle -> /redwood/lib/RedwoodMetal.bundle`. It is 5,133,742,080 bytes; SHA-256 is `47627a4b65db09ca205e6d8cc983aaf3683b05bd588257d346bc6a6a8292ae1a`.
- The paired private `v50-metal-photo-control.payload` is 32,155,656 bytes; SHA-256 is `67147bbf7875297e09696c45c361e2d18209213aa7e2a5f72d02f99983251384`. It includes the user-photo wallpaper path and sets `metal_generic=0` to bypass the empty optional fallback shader. Neither artifact has been staged or booted on-device. No lag fix or photo-rendering result is claimed. Both binaries and the source photo remain private.

## Performance assessment

Performance varied substantially across candidates. A console-handoff run reported approximately 33–34 FPS with pauses. A software-rendering async-node capture had windows from 49 and 52 FPS down to 29, 8, 6, and 4 FPS; those windows are not a controlled average. A later Metal candidate reached about 51–60 FPS, but its first display path tore.

The strongest measured performance result is a Metal plus refresh-paced configuration with six active CPUs and four copy threads, `dadascan` disabled. Its log recorded 269 frames in 5008 ms (about 53 FPS), with 8.584 ms per frame in the driver and 7.3–8.6 ms scaling. This removed the CPU-copy tearing seen with the earlier scanout path. It remains a candidate: repeat interactive tests and check the known `SBRendererService` abort and CPU fallback layers. Four-core software rendering alone was insufficient. Scale 2 helped slightly but had a status-bar compatibility regression.

The next performance run should recover or rebuild the six-core/four-thread Metal candidate and compare it with the software scale-3 baseline using equivalent Settings scroll and Settings-to-Home interactions. Record startup settling time, frame-window distribution, touch delivery latency, compositor assertions, and process restarts.

## Wallpaper assessment

The v47 black screen was directly associated with `sb_wallpaper=0`, which skipped `+[SBSUIWallpaperService restoreDefaultWallpaper]`. A later native PosterBoard path fixed the gradient case. PosterBoard initially had no registered extensions; `registerPlugin:` alone failed because LaunchServices received no MobileInstallation metadata. Registering the real GradientPoster application dictionary populated ExtensionKit. A valid LockScreen poster was then accepted after the unsupported Ambient/StandBy role was excluded.

The custom photo path is separate. The private source photo is 736×1318. A local 9:20 derivative is 841×1870, and a private v50 photo/control payload now includes the image-backed SpringBoard layer. Neither the payload nor image has been added to the repository, and the candidate has not been booted or confirmed on-device. The current code's `clockgrad` path draws a simple `CAGradientLayer`; it does not load a user image.

## Safety and data handling

- Recorded boot tests used RAM-staged images and report no Android partition writes.
- Donor IPSW contents, extracted Apple binaries, full raw device logs, payload binaries, and the user's private wallpaper are excluded from this repository.
- The secure-indicator guard can hide a camera or microphone indicator. Do not present this build as privacy-equivalent to stock iOS.

## Acceptance gates

1. **Photo wallpaper:** build a separate candidate using the user image through an image-backed wallpaper path; confirm correct composition and screenshots of both Home and Lock screens.
2. **Responsiveness:** bring up and connect GPU command submission to the renderer, then capture repeatable frame and latency measurements with no compositor aborts.
3. **App inventory:** account for each installed bundle and explain why only two icons are exposed.
4. **Display:** render the Lock Screen clock and verify an actual wake sequence.
5. **Privacy:** replace dropped secure-indicator layers with supported registration or clearly retain the limitation.