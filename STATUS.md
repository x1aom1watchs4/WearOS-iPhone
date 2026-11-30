# Project status

Updated: 2026-11-30

## Implemented in source
- SwiftUI iOS app target, minimum iOS 15.
- Windows PowerShell script to locate and download ARM64 Android and Wear OS SDK system-image packages.
- Optional transfer ZIP generation from the installed SDK image folders.
- iOS file importer that copies selected archives into Documents/GuestImages inside the app.

## Not implemented / not verified
- Android machine emulator: not integrated.
- Android boot: not implemented.
- Wear OS: not running.
- Imported ZIP archives: stored only; they are not unpacked or executed.
- IPA build: no successful run verified yet.
- TrollStore installation on iPhone 7: not tested.

Do not describe the project as a working Wear OS port until an Android guest and then Wear OS components boot successfully on-device.
