# Rustudio Mobile+

![Rustudio Mobile+ logo](assets/icons/mobile-plus-512.png)

**Touch-first Roblox Studio alternative for Android**, forked from [rustudio-org/rustudio](https://github.com/rustudio-org/rustudio).

> Independent project. Not made, endorsed, or supported by Roblox Corporation. Roblox and Roblox Studio are trademarks of Roblox Corporation. Licensed under GPL-3.0-only.

## Status

This repository currently contains a **baseline Android build** of upstream Rustudio `0.10.4` plus:

- original Rustudio Mobile+ launcher icon;
- app label changed to **Rustudio Mobile+**;
- Windows Android APK build support;
- reproducible logo generator;
- build/install documentation.

It is **not** yet a full Mobile+ feature implementation and does not claim full Roblox Studio parity.

## Download

Installable APK is attached to the [GitHub Releases](../../releases) page:

`RustudioMobilePlus-0.10.4-arm64-v8a.apk`

Requirements: Android 9+, ARM64 (`arm64-v8a`).

## Build from source

On Windows with Git for Windows, JDK 17, Rust 1.95+, Android SDK 35/NDK 27:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot'
$env:ANDROID_HOME = 'C:\Users\tama\AppData\Local\Temp\opencode\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
& 'E:\Git\bin\bash.exe' 'tools/android/build-windows.sh' --arm64 --profile agent
```

Output: `target/android/rustudio-<version>-arm64-v8a.apk`.

See [MOBILE-PLUS-CHANGES.md](MOBILE-PLUS-CHANGES.md) for the exact changes and verification status.

## Roadmap

The full plan was written before implementation:

`Rustudio-Mobile-Plus-Master-Plan.md` (in the original working directory; summarized in `MOBILE-PLUS-CHANGES.md`).

Priority:

1. touch-first Android MVP: project, Explorer, Properties, Luau editor, play test, file import/export;
2. reliability, performance, assets, UI editor, plugins, sync;
3. terrain, animation, cloud, multi-client, advanced tooling.

## License

GPL-3.0-only. Preserve upstream copyright/license notices, vendor licenses, and state modifications when redistributing.
