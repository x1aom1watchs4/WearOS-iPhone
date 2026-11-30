# Emulator backend assessment: QEMU / UTM

Updated: 2026-11-30

## Finding

UTM is an existing iOS/macOS virtual-machine frontend built on QEMU. Its upstream documentation says it supports iOS 15+ and ARM64 guests, and that its interpreter-only UTM SE build works without JIT but is slower. The full QEMU TCG path relies on JIT for practical performance.

Sources:
- https://docs.getutm.app/installation/ios/
- https://github.com/utmapp/UTM

## Relevance to iPhone 7 / iOS 15.8.8

- This gives the project a concrete emulator codebase to evaluate instead of inventing a virtual machine.
- iPhone 7 is an ARM64 device. An ARM64 Android guest is the first architecture worth testing.
- iOS does not provide the M1-class Hypervisor path on this iPhone. Any attempt would need QEMU software translation (TCG), not Apple's hardware virtualization.
- UTM's iOS documentation describes TrollStore-compatible packaging, but the Hypervisor feature is limited to M1 iPads or newer. That Hypervisor capability must not be assumed on iPhone 7.
- TCG performance on an A10 is unknown and may be too slow for a modern Android/Wear OS guest.

## Licensing / integration gate

UTM is Apache-2.0, but its repository notes that it also uses LGPL/GPL components. Before copying or linking code into this project, identify every dependency, preserve notices, and satisfy the corresponding source-distribution obligations. The safest initial step is a separate proof-of-concept branch/submodule or a documented upstream build, not copying a large codebase blindly.

## Wear OS guest gate

A generic ARM64 Android boot image is not automatically a Wear OS image. Wear OS requires a compatible system image, product configuration, graphics/input integration, and proprietary Google components where applicable. Do not claim Wear OS boots until a reproducible guest image actually reaches the Android/Wear OS UI.

## Next measurable milestone

Build or adapt a minimal QEMU TCG iOS target and boot a small ARM64 Linux guest first. Record:
1. whether the app launches on iOS 15;
2. whether JIT is available in the chosen TrollStore packaging;
3. guest boot success;
4. RAM use, CPU load, and boot time.

Only after that milestone should Android boot be attempted.
