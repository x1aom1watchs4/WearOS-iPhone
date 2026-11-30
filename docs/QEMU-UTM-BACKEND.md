# iOS emulator backend: QEMU through UTM

Updated: 2026-11-30

## Product architecture

WearOS-iPhone is an iOS application. Android and Wear OS are guest operating systems; they are not the application platform. The intended runtime is QEMU compiled for iOS ARM64, hosted by the SwiftUI app.

UTM is the most concrete upstream reference because it already adapts QEMU to iOS. Its codebase is more than a drop-in Swift package: it includes a custom QEMU fork, build scripts, dependencies, virtual-machine management and UI. A proper integration is therefore an iOS-porting task, not a change to an Android project.

## Verified upstream facts

- UTM supports iOS 15+ on compatible jailbroken/TrollStore setups.
- UTM's QEMU fork supports building QEMU as a shared library and has an ARM64 TCI interpreter path for JIT-less iOS.
- On iOS, UTM runs the QEMU main loop in a pthread; iOS does not provide the macOS Hypervisor.framework path.
- UTM's iOS build instructions require a recursive source checkout, prebuilt iOS sysroot dependencies (or building those dependencies), and Xcode.
- UTM documents a TrollStore-compatible IPA with JIT. Its Hypervisor capability is limited to M1 iPads or newer, so it is not usable as hardware acceleration on iPhone 7.

References:
- https://docs.getutm.app/installation/ios/
- https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md
- https://github.com/utmapp/UTM/blob/main/Documentation/Architecture.md

## iPhone 7 / iOS 15.8.8 implications

- Use the iOS ARM64 build, not a macOS, Android or simulator binary.
- Do not depend on Apple's Hypervisor.framework on this iPhone.
- First target the QEMU TCG path. JIT-enabled execution may improve performance where the TrollStore build and device allow it; the JIT-less TCI path is a fallback and is expected to be slower.
- Actual Android/Wear OS performance on A10 is unknown until measured on-device.

## Integration strategy

1. Start from the UTM iOS codebase or extract its iOS QEMU integration with all required submodules, build settings and license notices preserved.
2. Build the UTM iOS ARM64 sysroot dependencies on a macOS runner and produce a minimal iOS app that can initialize the QEMU engine.
3. Boot a small ARM64 Linux guest before attempting Android. Record boot success, memory use, CPU load, app lifecycle behavior and whether the OS suspends the VM.
4. Only after that proof, identify an Android guest format compatible with this QEMU machine model.
5. Attempt Wear OS only after Android boot is reproducible. Wear OS images need the matching virtual hardware and guest boot layout; an Android SDK AVD package is not automatically a generic QEMU disk.

## Build system reality

The user's Windows PC does not need Android Studio to build the iOS application. The iOS app is built with Xcode on the GitHub Actions macOS runner. UTM's documented dependency build expects macOS/Xcode tooling and upstream sysroot artifacts.

The existing project does not yet include UTM/QEMU source or binaries. No emulator engine is claimed to be integrated.

## Licensing

Before vendoring or linking UTM/QEMU, audit the exact source revision and every subcomponent. Preserve Apache, LGPL, GPL and other applicable notices and source-offer obligations. Do not copy binaries or source blindly.
