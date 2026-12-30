# Performance investigation

## Current assessment

**Status: the best measured path remains about 53 FPS; a new full-system photo/control candidate is built but has not been booted.** Earlier RedwoodMetal/CoreAnimation runs rendered the native Lock Screen Glass clock on the Adreno 830. The new candidate has no device FPS result yet, so the earlier measurement remains the performance reference.

## Candidate results

| Candidate/path | Result | Limitations |
|---|---|---|
| v47 GL plus display-controller scanout (`gl=1`, `dadascan=1`, Metal off) | Three later windows recorded 185 frames/5031 ms (about 36 FPS), 53/5168 ms (about 10 FPS), and 30/5006 ms (about 5 FPS). Longest frames were 77–84 ms. | Separate capture windows, not one average; the run became progressively less responsive. This is the closest logged baseline to the severe lag observed during the v47 boot. |
| Software render, scale 3 | Roughly 33–34 FPS in one console-handoff run, with pauses. Another async-node capture recorded windows at 49, 52, 29, 8, 6, and 4 FPS. | These are different capture windows and candidates, not a single controlled benchmark. Severe perceived lag remained. |
| Metal with `dadascan=1` | About 51–60 FPS and native Glass clock. | The CPU scaling copy raced panel scanout and produced tearing. |
| Metal with beat-paced scaling | `cpus=6`, `fb_threads=4`, `dadascan` off: 269 frames in 5008 ms, about 53 FPS. Driver reported 8584 μs per frame; scaling took about 7.3–8.6 ms. | Best measured candidate, but requires repeat Home/Settings interaction tests. Some layers still use CPU fallback. |
| Render scale 2 | Internal output 750×1624 instead of 1125×2436 (55.6% fewer pixels); user noticed a small improvement. | Status bar displayed the no-matching-provider diagnostic. Scale 3 remains the reference. |

The beat-paced configuration waits for the display refresh and uses four copy threads for the CPU scale-up. It is a different path from `dadascan=1`; do not combine their FPS and tear results.

## Metal and compositor

RedwoodMetal opened the Adreno 830 device, loaded its AIR compiler library, and compiled CoreAnimation pipelines. The integrated candidate displayed the native iOS Glass clock. This is stronger evidence than GMU startup alone and establishes that real UI layers reached the Metal path.

Known limits remain:

- `SBRendererService` must stay off the Metal client list; when it joined, the Lock Screen rendered black.
- Some CoreAnimation layers still take the CPU fallback.
- An integrated run recorded one `SBRendererService` abort while `backboardd` stayed up.
- The earlier `CA::OGL push_surface` missing-transient-surface abort was absent in one `CA_DISABLE_ASYNCHRONOUS=1` interaction capture, but lag remained in that software-rendering run.

Keep `CA_DISABLE_ASYNCHRONOUS=1` in the tested interaction baseline. It is a stability control, not the source of the 53 FPS result.

## Best recorded beat-paced configuration

```text
cpus=6 fb_threads=4 bootcpu=2
caenv=CA_DISABLE_ASYNCHRONOUS=1
dadagpu=6 dadagpu_keep=1
metal=1 metal_procs=backboardd metal_arch=0x01000017,0xc camtl=1

xuanyuantouch=1 dadatouch=1 touch_half_ns=2000 dadatouch_delay=1
touch_chunked=1 dadabuttons=1 buttons_steps=5
```

The packaging script in the local engineering tree is `docs/xuanyuan/tools/package-metal-paced.sh`. The resulting device payload is not published in this repository.

## Separate wallpaper candidate

A private v48-photo-final payload was packaged from the v47 root and configuration with a SpringBoard image layer and the user's local PNG. It retains the v47 software/GL and display-controller-scanout settings (gl=1, dadascan=1, four CPUs, two framebuffer threads). This candidate is a wallpaper experiment, not a performance fix. No device boot or frame capture has been recorded for it.

## Build and reproduction status

A complete system candidate, `system-v51-complete.apfs`, was generated from the intact 23G90 v15 donor APFS and its manifest. The builder reported 62,060 files, 24,674 directories, and 799 symbolic links. The new manifest entry exposes `System/Library/Extensions/RedwoodMetal.bundle` at `/redwood/lib/RedwoodMetal.bundle`. The image is 5,133,742,080 bytes (SHA-256 `47627a4b65db09ca205e6d8cc983aaf3683b05bd588257d346bc6a6a8292ae1a`).

The paired private `v50-metal-photo-control.payload` is 32,155,656 bytes (SHA-256 `67147bbf7875297e09696c45c361e2d18209213aa7e2a5f72d02f99983251384`). It contains the user-photo wallpaper candidate and uses `metal_generic=0` to avoid the empty optional generic fallback shader. The system image and payload are separate RAM-staged artifacts; neither the binaries nor the user image are published here.

These candidates have not been loaded onto the phone or booted. No performance gain, visual wallpaper result, or stability result is claimed for them. The 53 FPS result above remains attributed to the earlier measured candidate.

## Next controlled validation

1. When the target is available, RAM-stage the v51 system image and boot the paired v50 photo/control payload.
2. Confirm Home and Lock Screen composition, then capture the same 60-second Home, Settings-scroll, and Settings-to-Home sequence as the scale-3 software baseline.
3. Record frame windows, touch delivery, visual tearing, compositor assertions, and process restarts.
4. Retain the candidate as a performance improvement only if the gain repeats without regressions in Home, Lock Screen, or input.

## Not established

- No stable long-run FPS average or all-day stability claim.
- No claim that all CoreAnimation layers are hardware-rendered.
- No claim that additional CPU cores alone fix the lag.