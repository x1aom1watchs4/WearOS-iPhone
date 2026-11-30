# WearOS-iPhone — iOS virtual-machine host

The target is one **iOS app for iPhone 7 / iOS 15.8.8**. Android and Wear OS are guest systems that the iOS app is intended to run. This is not an Android application.

The Windows PC is only the development machine. The iOS app is built on a macOS GitHub Actions runner with Xcode.

## Active iOS engine build

The new workflow `.github/workflows/build-utm-ios.yml` checks out pinned upstream UTM/QEMU source with submodules, builds the ARM64 iOS sysroot and app, changes the app display name to **WearOS Runtime**, and packages a TrollStore-oriented IPA.

This is the initial engine-host milestone. The app is based on the upstream UTM VM host; it is not yet a purpose-built Wear OS launcher or a preconfigured Android/Wear OS machine.

## Current project code

- SwiftUI iOS shell targeting iOS 15.
- File importer can copy selected ZIP archives to the app's private Documents/GuestImages directory.
- UTM/QEMU iOS source is built by the dedicated macOS workflow, not compiled as an Android app.

## Not yet verified

- The UTM/QEMU workflow has not yet produced a successful IPA artifact.
- The resulting app has not yet been installed or launched on the physical iPhone 7.
- No ARM64 guest has been booted on this iPhone.
- Android and Wear OS are not running.
- A generic Android SDK AVD archive is not automatically a QEMU-compatible disk image.

## Build

Open GitHub Actions and run **Build WearOS Runtime iOS (UTM/QEMU)**. The output artifact is `WearOS-iPhone-QEMU-iOS-arm64-TrollStore`. The previous SwiftUI-only shell build is retained as a manual diagnostic workflow and does not contain an emulator.

## Device constraints

iPhone 7 cannot use UTM's M1-iPad-only Hypervisor acceleration. The guest must use QEMU software emulation (TCG); actual speed on the A10 is unknown and may be inadequate.

## Next milestones

1. Produce the iOS ARM64 UTM/QEMU IPA.
2. Install and launch it on iPhone 7, confirming the app opens.
3. Boot a small ARM64 test guest and measure performance.
4. Only then identify a matching Android guest format and subsequently Wear OS.

## Upstream attribution

The VM host uses upstream UTM at the commit recorded in the build workflow. See [UTM source and licensing notes](docs/UTM-SOURCE-NOTICES.md) and [the QEMU host build guide](docs/IOS-QEMU-BUILD.md).
