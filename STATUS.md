# Project status

Updated: 2026-11-30

## Product target
- One iOS app for iPhone 7 / iOS 15.8.8.
- Android and Wear OS are guest operating systems hosted by the iOS app.
- Windows is the development machine; Xcode runs on a macOS GitHub Actions runner.

## Implemented in source
- SwiftUI iOS shell, minimum iOS 15, with local ZIP archive import/storage.
- Dedicated macOS GitHub Actions workflow to build pinned upstream UTM/QEMU for iOS ARM64 and package a TrollStore-oriented IPA.
- Upstream source revision and licensing notes.

## Pending / not verified
- The new UTM/QEMU workflow has not yet completed successfully.
- No verified IPA artifact yet.
- No installation or launch test on iPhone 7.
- No ARM64 guest has booted on the device.
- Android is not running.
- Wear OS is not running.
- No guest image is bundled or configured yet.

## Current architecture decision
Use the upstream UTM iOS application as the initial QEMU host base instead of trying to embed the desktop Android Emulator into a custom iOS shell. The build workflow sets the app display name to WearOS Runtime. This is an initial host-engine milestone, not a finished Wear OS product.

## Next test
Build the IPA, install and launch it on iPhone 7, then boot a small ARM64 test guest with QEMU TCG and measure performance. Only after that should Android and Wear OS guest integration begin.
