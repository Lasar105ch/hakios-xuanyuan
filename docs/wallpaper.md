# Wallpaper integration

## Verified path

The first v47 wallpaper run used `sb_wallpaper=0`; SpringBoard skipped `+[SBSUIWallpaperService restoreDefaultWallpaper]`, leaving a black background. That explains the v47 result.

Later work brought up PosterBoard's native wallpaper path. The guest initially had no registered PosterBoard extensions. A plain `registerPlugin:` call failed because LaunchServices received no MobileInstallation metadata. Registering the real GradientPoster application metadata populated ExtensionKit; native poster configuration creation succeeded. The LockScreen role update succeeded after the unsupported Ambient/StandBy role was removed. Device screenshots confirmed the cyan-blue GradientPoster on Home and Lock screens.

StandBy wallpaper is not supported because the corresponding provider is absent. One later RedwoodMetal candidate rendered the native Lock Screen Glass clock, while an earlier wallpaper-restored software candidate had no clock digits. Physical display wake remains unresolved.

## User photo

The user supplied a portrait cat photo for a custom wallpaper. The original file remains private and is not stored in this repository. Its source dimensions are 736×1318. A local 9:20 derivative at 841×1870 was prepared to avoid cutting into the cat with the target screen's narrower aspect ratio. The derivative is an image-generation edit, not a pixel-identical extension of the source.

**Status: private image candidate built; device validation pending.** A separate `libhakiphotowall.dylib` loads `/redwood/share/haki-wallpaper.png` and inserts an aspect-fill `UIImageView` into matching SpringBoard Wallpaper/CoverSheet windows when the boot arguments contain `photowall=1`. It is injected only into SpringBoard and does not alter the existing PosterBoard implementation. The local `v48-photo-final` candidate was packaged from the v47 root/configuration with the private image and this library; it has not been booted. This is a visual fallback, not a native PosterBoard photo configuration, and Home/Lock rendering is not yet confirmed.

## Integration plan

1. Boot the private v48-photo candidate and confirm that the image is visible beneath the Lock Screen and Home Screen.
2. Check framing, navigation between Lock and Home, relaunch behavior, and boot stability from device captures.
3. Keep native PosterBoard photo support as a separate follow-up; the current image layer does not provide PosterBoard persistence or settings integration.
4. Record candidate/root hashes and device results without publishing the personal image or donor IPSW.

Do not replace the successful native wallpaper path with an unverified direct layer overlay and call it a PosterBoard fix.