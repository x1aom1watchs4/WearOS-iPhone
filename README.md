# WearOS-iPhone

Research project to investigate running genuine Android/Wear OS components inside an iOS app on an iPhone 7 (A10, iOS 15.8.8).

## Current implementation in source

- Native SwiftUI iOS app project targeting iOS 15.
- Windows PowerShell helper to download Android and Wear OS ARM64 system-image packages through the Android SDK Manager.
- Optional ZIP packaging for transfer to iPhone.
- iOS file importer that copies selected guest archives into the app's private Documents/GuestImages directory.

## Not implemented / not verified

- No CPU/machine emulator is integrated.
- No Android guest boots.
- No Wear OS guest boots; Google Play Services and the full Wear OS runtime are not running in this app.
- The guest ZIP archives are stored but not unpacked or executed.
- IPA build and TrollStore installation on iPhone 7 are not yet verified.

## Download guest images

See [docs/GUEST-IMAGES.md](docs/GUEST-IMAGES.md). The downloader uses Google's Android SDK package manager on Windows and honors the SDK license flow. Large SDK binaries are not committed to Git.

## Build

GitHub Actions runs on pushes to main and can also be started manually from Actions → Build iOS IPA → Run workflow.

The output is intended to be an unsigned IPA for compatible sideloading. A successful Xcode build alone would not prove Android/Wear OS emulation works.

## Engineering direction

The next major milestone is a compatible ARM64 emulator backend. The official SDK AVD images are not generic QEMU disks; the virtual device model, kernel/ramdisk, partition layout, graphics, input, and runtime integration still have to be solved and tested. A10 performance is unknown.
