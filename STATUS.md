# Project status

Updated: 2026-11-30

## Product target
- Native iOS application for iPhone 7 / iOS 15.8.8.
- Android and Wear OS are intended guest operating systems inside the iOS app.
- Windows is the development machine; Xcode runs on a macOS CI runner.

## Implemented in source
- SwiftUI iOS app project, minimum iOS 15.
- Importer copies selected ZIP archives to the app's private Documents/GuestImages directory.
- GitHub Actions workflow for an unsigned iOS IPA.

## Not implemented / not verified
- QEMU/UTM engine is not integrated.
- No ARM64 guest has booted.
- Android is not running.
- Wear OS is not running.
- Imported archives are stored only; they are not unpacked or executed.
- Successful IPA build and TrollStore installation on iPhone 7 are not verified.

## Next engineering milestone
Build the UTM/QEMU iOS ARM64 engine on macOS CI and prove boot of a small ARM64 Linux guest using software translation. Do not make Android SDK downloads a prerequisite before the engine's accepted guest format is known.

Do not describe the project as a working Android or Wear OS port until guests boot successfully on the physical iPhone 7.
