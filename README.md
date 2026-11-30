# WearOS-iPhone — native iOS host app

The product being built is an **iOS app for iPhone 7 running iOS 15.8.8**. Android and Wear OS are guest operating systems that the iOS app is intended to host. This repository is not an Android application.

The Windows PC is only the development/control machine. Xcode builds the iOS app on a macOS GitHub Actions runner.

## Current verified code

- Native SwiftUI iOS app project, deployment target iOS 15.
- App can import ZIP packages and copy them into its private Documents/GuestImages folder.
- Windows helper script exists for optional Android SDK package research; it is not required to build the iOS app.

## Not implemented or verified

- QEMU/UTM engine is not linked into this app.
- No Android guest boots.
- No Wear OS guest boots.
- Imported ZIP files are stored only; they are not unpacked or executed.
- A successful unsigned IPA build and TrollStore installation on iPhone 7 have not yet been verified.

## Correct engineering route

1. Use the iOS-specific QEMU implementation from UTM as the emulator-engine basis, rather than trying to run the desktop Android Emulator inside iOS.
2. Build the ARM64 iOS engine on a macOS/Xcode runner. UTM's own iOS build requires its source/submodules and iOS sysroot dependencies.
3. Prove that a minimal ARM64 guest boots on iPhone 7 using QEMU TCG.
4. Only then add a compatible Android guest image, and after Android works, a Wear OS image and its required device configuration.

The iPhone 7 cannot use UTM's M1-iPad-only Hypervisor acceleration. The realistic path is software emulation; performance on its A10 chip must be measured and may be inadequate.

## Build

The workflow is in .github/workflows/build-ipa.yml. It targets an iOS app and uses an Apple macOS runner with Xcode. Android Studio is not needed to build this iOS application.

## Guest images

The optional guest image notes in docs/GUEST-IMAGES.md are deferred research. Android SDK AVD packages are not universal raw QEMU disks and are not currently needed. Do not download them until the iOS QEMU backend and its expected guest format have been established.
