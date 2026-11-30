# iOS launcher

This is a minimal SwiftUI iOS app shell for the iPhone 7 target (iOS 15.8.8).

## Build

Open the project in Xcode on macOS and add `WearOSLauncher/WearOSLauncherApp.swift` to an iOS App target with a deployment target compatible with iOS 15.

## Runtime status

This shell does not contain Android or Wear OS. A normal iOS app cannot start a full Android/Wear OS virtual machine using Apple's public iOS SDK. The app deliberately reports that the runtime is unavailable rather than showing a fake boot screen.

## Next gate

A genuine guest runtime would require a technically supported execution backend that can run within iOS app restrictions. No such backend has been integrated or verified for iPhone 7 / iOS 15.8.8. The next step is a feasibility prototype, not a cosmetic watch UI.
