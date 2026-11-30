# iOS emulator backend: QEMU through UTM

Updated: 2026-11-30

## Product architecture

WearOS-iPhone is an iOS application. Android and Wear OS are guest operating systems; they are not the application platform. The host runtime is built from the iOS-specific UTM application and its QEMU engine.

The UTM codebase includes its own SwiftUI interface, VM management, custom QEMU fork, build scripts and native dependencies. The first milestone uses this iOS VM host as the app base and brands its display name as **WearOS Runtime**. It is not a drop-in Swift package that can be linked into the small existing SwiftUI shell.

## Active build implementation

Workflow: `.github/workflows/build-utm-ios.yml`.

It:
1. Checks out a pinned UTM revision and all submodules.
2. Builds UTM's iOS ARM64 dependencies and QEMU sysroot.
3. Builds the `iOS` scheme for the physical iPhone SDK.
4. Changes the display name to WearOS Runtime.
5. Packages with upstream `package.sh ipa-hv` and uploads the IPA.

A successful CI artifact will prove only that the app can be built. Physical installation, launch and guest boot still require testing on the iPhone 7.

## Upstream facts

- UTM supports iOS 15+ on compatible jailbroken/TrollStore setups.
- UTM's custom QEMU supports ARM64 TCI for JIT-less iOS and a standard TCG build path.
- Apple's Hypervisor.framework is not available on iOS.
- UTM documents a TrollStore-compatible IPA. Hypervisor acceleration is limited to M1 iPads or newer.
- UTM's iOS build requires a recursive source checkout, a matching iOS sysroot, and Xcode.

References:
- https://docs.getutm.app/installation/ios/
- https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md
- https://github.com/utmapp/UTM/blob/main/Documentation/Architecture.md

## iPhone 7 / iOS 15.8.8

- Target iOS ARM64, not macOS, Android or simulator.
- Do not depend on Apple's Hypervisor.framework.
- The first build uses QEMU TCG. Any JIT capability depends on the selected TrollStore packaging and device behavior.
- Actual Android/Wear OS performance on A10 is unknown until measured on-device.

## Guest OS integration

A generic Android SDK AVD archive is not automatically a QEMU disk. Guest format, firmware, kernel/ramdisk, storage layout, virtual hardware, graphics and input must match. First boot a small ARM64 test guest, then integrate an Android guest, and only after that evaluate Wear OS.

## Licensing

The workflow pins UTM source and recursively checks out submodules. UTM is Apache-2.0 and includes third-party components under additional licenses, including LGPL/GPL. Preserve upstream notices and comply with each component's source-distribution obligations. See [UTM-SOURCE-NOTICES.md](UTM-SOURCE-NOTICES.md).
