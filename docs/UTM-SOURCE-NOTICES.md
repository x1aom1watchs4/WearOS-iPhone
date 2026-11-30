# Upstream source and licensing notes

The iOS QEMU host build uses upstream UTM, not a clean-room emulator implementation.

- Upstream repository: https://github.com/utmapp/UTM
- Pinned source commit: 3d4b8d8cb1ce93a8b1a9610695c12487685f0c15
- iOS build instructions: https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md
- UTM license: Apache-2.0, with additional third-party dependencies and components under other licenses, including LGPL/GPL components.

The build workflow checks out the pinned source with all Git submodules. Before distributing an IPA outside personal testing, review the exact licenses and source-code availability requirements for the linked and bundled components. Do not remove upstream copyright notices.
