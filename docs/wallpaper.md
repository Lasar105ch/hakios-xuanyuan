# Wallpaper integration

## Verified path

The first v47 wallpaper run used `sb_wallpaper=0`; SpringBoard skipped `+[SBSUIWallpaperService restoreDefaultWallpaper]`, leaving a black background. That explains the v47 result.

Later work brought up PosterBoard's native wallpaper path. The guest initially had no registered PosterBoard extensions. A plain `registerPlugin:` call failed because LaunchServices received no MobileInstallation metadata. Registering the real GradientPoster application metadata populated ExtensionKit; native poster configuration creation succeeded. The LockScreen role update succeeded after the unsupported Ambient/StandBy role was removed. Device screenshots confirmed the cyan-blue GradientPoster on Home and Lock screens.

StandBy wallpaper is not supported because the corresponding provider is absent. One later RedwoodMetal candidate rendered the native Lock Screen Glass clock, while an earlier wallpaper-restored software candidate had no clock digits. Physical display wake remains unresolved.

## User photo

The user supplied a portrait cat photo for a custom wallpaper. The original file remains private and is not stored in this repository. Its source dimensions are 736×1318. A local 9:20 derivative at 841×1870 was prepared to avoid cutting into the cat with the target screen's narrower aspect ratio. The derivative is an image-generation edit, not a pixel-identical extension of the source.

**Status: not yet integrated or tested on the phone.** The current `clockgrad` injection inserts a `CAGradientLayer`; it does not load an image. The confirmed GradientPoster path therefore cannot yet be claimed to support the supplied photo.

## Integration plan

1. Keep the private image in a local, RAM-staged candidate only; do not add it to GitHub.
2. Inspect the real PosterBoard provider/configuration API used by the successful GradientPoster path and add a static image-backed configuration or a supported file-backed provider.
3. Keep the known-good gradient candidate intact and create a separately named photo candidate.
4. Verify the photo's framing, display dimensions, Home and Lock Screen rendering, and boot stability from device screenshots.
5. Record the payload/root hashes and results without publishing the personal image or donor IPSW.

Do not replace the successful native wallpaper path with an unverified direct layer overlay and call it a PosterBoard fix.