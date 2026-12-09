# Building BattleRush2D

The project targets **Godot 4.7.2 Standard**. Export templates for the same version must be installed. The repository includes four presets in `export_presets.cfg`: macOS, Windows, Linux, and Android.

## One-time setup

- Install Godot 4.7.2 and its matching export templates.
- macOS universal export requires **Rendering → Textures → VRAM Compression → Import ETC2 ASTC**; it is enabled in `project.godot`.
- Android export requires OpenJDK 17, Android SDK build-tools, and an Android debug keystore configured in Godot's editor settings. The local build was produced with:
  - JDK: `tools/jdk/Contents/Home`
  - Android SDK: `/Users/malek/Library/Android/sdk`
  - Debug keystore: `/Users/malek/Library/Application Support/Godot/keystores/debug.keystore`
  - Debug alias: `androiddebugkey`, store/key password `android`

## Import and check

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --import
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --quit-after 60
```

## Export commands

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "macOS" builds/macos/BattleRush2D.zip
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "Windows" builds/windows/BattleRush2D.exe
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "Linux" builds/linux/BattleRush2D.x86_64
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-debug "Android" builds/android/BattleRush2D.apk
```

Outputs:

- `builds/macos/BattleRush2D.zip` — unsigned universal macOS app bundle.
- `builds/windows/BattleRush2D.exe` — single-file Windows x86_64 executable.
- `builds/linux/BattleRush2D.x86_64` — single-file Linux x86_64 executable.
- `builds/android/BattleRush2D.apk` — debug-signed Android APK (arm64-v8a).

The export presets exclude `tests/`, `tools/`, and `online/worker/`. The bundled `online/online_config.cfg` remains available for an optional default directory URL.

## Distribution caveats

- macOS builds are **unsigned**. Gatekeeper blocks them until the user right-clicks the app and chooses **Open**, or removes the quarantine attribute manually. Signing/notarization needs an Apple Developer account.
- Windows builds are **unsigned**. SmartScreen may warn until the user chooses to run anyway. Code signing needs a Windows signing certificate.
- The Android APK is a **debug** build and is not suitable for Play Store submission. Release distribution needs a private release keystore and a signed release export.
- Windows, Linux, and physical Android builds were produced but **not run on their target operating systems/devices** in this environment. The macOS build was launched headlessly as a smoke test.

## Versioning

Update these together before a release:

- `config/version` in `project.godot`
- `application/short_version` and `application/version` in the macOS preset
- `version/code` and `version/name` in the Android preset
- the build label drawn on the menu footer in `scripts/game.gd`
