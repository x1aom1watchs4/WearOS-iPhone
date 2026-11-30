# WearOS-iPhone

Research project to investigate running genuine Android/Wear OS components inside an iOS app on an iPhone 7 (A10, iOS 15.8.8).

## Current verified implementation

- Native SwiftUI iOS app project targeting iOS 15.
- Local file picker that reads metadata for a selected Android image/archive.
- GitHub Actions workflow that builds an unsigned IPA artifact.

## Not implemented

- No CPU/machine emulator is integrated.
- No Android guest boots.
- No Wear OS framework, Google Play Services, or Samsung watch firmware is included.
- The file picker is input plumbing only; selecting an image does not run it.

## Build

GitHub Actions runs on pushes to `main` and can also be started manually from Actions → Build iOS IPA → Run workflow.

The output is an **unsigned IPA**. It is intended for testing with a compatible sideloading tool such as TrollStore, but installation has not yet been verified on an iPhone 7. A successful Xcode build does not mean Android/Wear OS emulation works.

## Engineering direction

The next major milestone is to evaluate and integrate a real ARM64 machine emulator capable of running an Android guest on iOS 15/A10. This requires a compatible emulator port, guest boot image, memory/storage management, and performance testing. Until that exists, the app must continue to report the guest as not running.
