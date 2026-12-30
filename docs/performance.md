# Performance investigation

## Current result

**Status: severe lag; no verified full UI acceleration.** SpringBoard and Settings work, but interaction performance is not yet normal.

## Measurements and observations

| Observation | Result | Qualification |
|---|---|---|
| Console-handoff run | Roughly 33–34 FPS with long pauses. | A device observation, not a controlled average. |
| Async-node control | Captured windows: 49, 52, 29, 8, 6, and 4 FPS. | Windows vary by phase and are not a representative aggregate. |
| CPU configuration | Four active cores reported at about 1.991 GHz; user still reported severe lag. | More CPU alone did not make the UI usable. |
| Render scale 2 | Internal render size 750×1624 instead of 1125×2436; 55.6% fewer pixels. User reported a small improvement. | A red status bar indicated no matching system status-bar provider. |
| GPU | Adreno 830 phase 1–3 bring-up passed, including GMU firmware start and HFI queues. | Command submission and UI acceleration are unverified. |

## Stability findings

An earlier interaction caused `CA::OGL push_surface` to assert because a transient surface was not present in the compositor's list. `backboardd` then aborted and SpringBoard restarted. The symbolized path included `Context::push_surface`, `AsynchronousNode::retain_surface`, and `ImagingNode::render`.

`CA_DISABLE_BACKDROP_CACHE=1` did not prevent the failure. A separate `CA_DISABLE_ASYNCHRONOUS=1` run completed the tested Settings/Home interaction without that assertion or the black spinner. The user still reported lag. Keep the async setting in the measured stability baseline; do not call it a speed fix or long-term stability proof.

## Interpretation

The software renderer and missing GPU command path are the main performance targets. The evidence does not yet isolate one exact hot loop. Lower render scale reduces pixel work but only slightly helped and introduced a UI provider mismatch. Additional CPU flags should not be treated as a substitute for renderer acceleration.

## Next controlled run

Use one known-good root and kernel candidate, with the asynchronous-rendering workaround and scale 3. Repeat the same Home, Settings scroll, and return-to-Home sequence. Record frame windows, input-delivery latency, and all compositor/backboardd restarts. Then compare a separate scale-2 candidate to quantify the tradeoff.

GPU work should continue from the phase-3 GMU/HFI result toward command queues, command submission, and a userland renderer bridge. Mark acceleration complete only after a real SpringBoard frame is rendered through that path and repeatable measurements improve without compositor errors.

## Not established

- No stable FPS average or all-day stability claim.
- No proof that `cpus=4` is optimal.
- No proof that GPU firmware startup means the UI uses the GPU.
- No performance improvement from `CA_DISABLE_ASYNCHRONOUS=1`.