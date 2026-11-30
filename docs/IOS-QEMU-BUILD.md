# QEMU iOS host build

The product target is an iOS application for iPhone 7 / iOS 15.8.8. This workflow builds a TrollStore-oriented ARM64 iOS host based on the upstream UTM application and its QEMU engine.

## Build pipeline

1. Checkout a pinned UTM source revision, including all submodules.
2. Build the upstream iOS ARM64 sysroot and QEMU dependencies.
3. Build the UTM iOS application for the physical iPhone SDK (not Android, not macOS, and not the simulator).
4. Set the app display name to WearOS Runtime.
5. Package using upstream UTM's `ipa-hv` mode and upload the IPA as a GitHub Actions artifact.

The workflow is `.github/workflows/build-utm-ios.yml`. It starts on a commit to the workflow file or manually from Actions → Build WearOS Runtime iOS (UTM/QEMU) → Run workflow.

## What this proves

A successful run proves that the pinned upstream UTM/QEMU host can be compiled into an ARM64 iOS application package. It does not yet prove on-device boot on iPhone 7.

## Device and guest limitations

- iPhone 7 cannot use UTM's M1-iPad-only iOS Hypervisor acceleration. The guest must use QEMU software emulation (TCG); actual speed on A10 is unknown.
- The artifact is a UTM-derived VM host with the display name WearOS Runtime. It is not yet a purpose-built Wear OS launcher or a preconfigured Android/Wear OS machine.
- No Android or Wear OS guest image is bundled yet.
- A generic Android SDK AVD archive is not automatically a QEMU disk. Guest image format and virtual hardware must be matched after the host engine boots.
- TrollStore's ability to install an IPA does not guarantee a guest OS will be fast enough or boot.

## Upstream and licensing

The build uses upstream UTM at commit `3d4b8d8cb1ce93a8b1a9610695c12487685f0c15`, including recursive submodules. UTM is Apache-2.0 and includes third-party components under additional licenses, including LGPL/GPL components. Preserve the upstream source and all associated notices when redistributing. The build info artifact records the exact source revision.

References:
- https://github.com/utmapp/UTM
- https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md
- https://github.com/utmapp/UTM/blob/main/Documentation/Architecture.md
