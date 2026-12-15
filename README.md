# hakios-arm64e-xuanwu (WIP)

RAM-only XNU / iOS userland bring-up on the **Xiaomi 15 Ultra** (`xuanyuan` / Qualcomm `SM8750`).

> **Status:** Early Work-in-Progress (headless userland bring-up).  
> Everything currently runs **RAM-only** via `fastboot` (`oem ramdisk` + `oem run`)-device storage partitions (`super`, userdata, etc.) are untouched.

---

## What Works Right Now

- **XNU Kernel & Early Hardware Bring-Up:** Boots cleanly into userland (`launchd`) in RAM-only mode on `xuanyuan`.
- **Kernel Stubs (`HakiosStubs.cpp`):**
  - `IOWatchdog` stub clears watchdog disable checks.
  - `AppleEmbeddedNVMeController` stub reports `AppleNANDStatus=Ready` so early storage gates pass without physical NAND.
- **`launchd` & Early Processes:** Starts `launchd` and early processes (such as `driverkitd`) with ~40 active programs and stable kernel memory snapshots on the slim rootfs image.
- **`restored_external`:** Clears early initialization gates, reaches `enable_usb`, stays alive without crashing, and opens its restore listener sockets (`:::5000` and `:::62078`).
- **Large Resident RAM Staging (`>4 GB`):** Successfully splits and stages multi-gigabyte APFS images (`~6.03 GiB`) into RAM across multiple `fastboot` transfers using `oem ramdisk` + `oem ramdisk append` within the `~6.85 GiB` resident headroom.
- **`dyld_shared_cache` Extraction:** Extracted the boot-usable `dyld_shared_cache_arm64e` files (header, `.atlas`, and `.01`–`.83` segments, ~4.99 GiB without `.symbols`) from the iOS IPSW Cryptex image and packed them into `System/Cryptexes/OS/System/Library/Caches/com.apple.dyld/`.

---

## What Doesn't Work Yet

- **Full `dyld_shared_cache` Boot (`6.03 GiB` image):** Hitting a pre-userland `kmem` sizing panic (`free_size` unsigned underflow in `kmem_add_extra_claims` / `vm_kern.c`) when the ~6 GiB resident image shifts kernel virtual address hole geometry. A bounds/underflow patch is ready to test next.
- **Core Background Daemons:** Services like `logd`, `cfprefsd`, `notification_center`, and `logger` fail to spawn yet because they depend on the shared cache and missing runtime/persona state.
- **Writable `/var` & `Data` Volume Mount:** `launchd` does not mount the `Data` volume yet, leaving `/var` and persistent userland state unmounted/read-only.
- **Display, Touch, GPU, Audio, Cellular & SEP:** No SpringBoard, graphics compositor, touchscreen input, radios, or Secure Enclave services—current boots are strictly headless.

---

## Memory & Boot Layout Notes

- **Loader Window:** `7.75 GB` total physical window (`0x1F0000000`), leaving `~6.85 GiB` usable for the resident APFS image after `RESIDENT_RD_OFFSET` and the `768 MB` (`0x30000000`) kernel reserve.
- **4 GB Fastboot Transfer Limit:** Because a single `fastboot` download is capped at 32-bit size (`<= 4 GB`), images larger than 4 GB are staged in chunks (`oem ramdisk` followed by `oem ramdisk append`).
- **Shared Cache Lookup:** On iOS `arm64e`, `vm_unix.c` skips directory enforcement (`scdir_enforce = 0`) and only checks that mapped cache files live on the root or preboot volume, allowing the split cache files to sit directly inside `System/Cryptexes/OS/System/Library/Caches/com.apple.dyld/`.

---

## Source

- Full source and guide how to boot will be posted after the first full boot to springboard!
