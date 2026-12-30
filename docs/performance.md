# Performance investigation

## Current assessment

**Status: a substantially faster Metal candidate is measured, but repeatable interactive stability is still open.** A later RedwoodMetal/CoreAnimation run rendered the native Lock Screen Glass clock on the Adreno 830. The best recorded display path reached about 53 FPS in a 5-second window.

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

The Mesa 26.2.5 AIR compiler has now been rebuilt locally, so the earlier “no compiler artifacts” statement is stale. The result is not yet a replacement for the measured 53 FPS candidate: the companion Metal bundle contains a zero-length optional fallback shader, and the inspected v15 system root has no RedwoodMetal extension symlink. The updated compiler and bundle have not been tested on-device. Keep the 53 FPS result attributed to the earlier measured candidate; do not present this rebuild as a performance improvement.

A boot-ready reproduction still needs a valid fallback AIR blob or a controlled test configuration that avoids it, the system plug-in discovery link, and an on-device run with equivalent Home and Settings interactions.

## Next controlled validation

1. Build a controlled package with the RedwoodMetal system-extension link. Because the current fallback AIR is empty, use `metal_generic=0` only as a diagnostic control or supply a valid fallback; preserve the earlier 53 FPS result as a separate measurement.
2. Run the same 60-second Home, Settings-scroll, and Settings-to-Home sequence on the candidate and the scale-3 software baseline.
3. Record frame windows, touch delivery, visual tearing, compositor assertions, and process restarts.
4. Check whether the `SBRendererService` abort affects the visible shell or only the service.
5. Retain the candidate only if the frame pacing gain repeats without regressions in Home, Lock Screen, or input.

## Not established

- No stable long-run FPS average or all-day stability claim.
- No claim that all CoreAnimation layers are hardware-rendered.
- No claim that additional CPU cores alone fix the lag.