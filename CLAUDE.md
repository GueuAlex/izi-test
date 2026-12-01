# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**izi_test** ("Test IziAdmin") is a small Android-only Flutter app. IziBillet volunteers install it before the 13 December 2026 event to check that their phone can run IziAdmin's entry control: Android version, rear camera, QR reading, sticker reader, sound and vibration. The result is sent by WhatsApp.

It replaces the web test page (GueuAlex/devices-test) on Android. iPhones keep the web page.

- **Flutter:** 3.38.3 (Dart 3.10.1), Riverpod 2 (`Notifier`), no router (one flow, screens switched by `TestFlowState.screen`)
- **No server, no `.env`.** Settings live in `lib/core/config/test_config.dart`.

## Commands

```bash
flutter pub get
flutter run
flutter analyze        # must stay at zero issues
flutter test
dart run icons_launcher:create
```

## Architecture

```
lib/
├── main.dart          # edge-to-edge, portrait, ProviderScope
├── app/app.dart       # MaterialApp (fr), SystemBarsStyle
├── core/              # config, theme (copied from IziAdmin), widgets, device probe, feedback, clock
└── features/compatibility/
    ├── data/          # ResultSender (WhatsApp, clipboard fallback)
    ├── application/   # TestFlowController, state, verdict rules, step lines, WhatsApp message
    └── presentation/  # one screen per TestScreen, TestFlowScreen switches between them
```

- `presentation` only talks to `application`. A `StatefulWidget` only owns a controller.
- Theme tokens and components come from IziAdmin; never hard-code a colour or a text style.
- The verdict rules (`application/verdict.dart`) mirror the web page's `verdict.js`: change both together.

## Sticker reader

`MainActivity.kt` answers `izi_test/device` → `stickerReader` with `ok`, `off`, `absent` or `unknown`, using `PackageManager.hasSystemFeature` and the default adapter. It never opens a reader session and the manifest declares no permission for it, so no system window appears.

## Confidentiality

Never name the sticker technology in any text a volunteer can see (UI, app label, store text): say "stickers" or "lecture des stickers". `test/app/confidential_texts_test.dart` checks every string literal in `lib` and the Android labels.

## Tests

- Fakes in `test/support/fakes.dart` (`TestWorld`: phone, camera, clock, feedback, sender, settings).
- `test/features/compatibility/test_flow_test.dart` drives the whole flow.

## Release

```bash
flutter build apk --release --target-platform android-arm,android-arm64
```

- Signed with `android/app/izi-test-release.jks`, passwords in `android/key.properties`. Both are git-ignored (the repo is public): never commit them, never print the passwords. Without them the release build fails instead of falling back to the debug key.
- ARM only: `packaging.jniLibs.excludes` drops the plugins' x86 libraries.
- `minSdk` stays `flutter.minSdkVersion` (Android 7): Flutter rewrites any lower value at build time.
