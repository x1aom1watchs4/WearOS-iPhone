# Android and Wear OS guest-image research (deferred)

**This is not a step required from the user right now.** WearOS-iPhone is an iOS application. Android and Wear OS would run as guest systems inside its iOS-hosted QEMU engine. You do not need to create an Android app or install Android Studio to build the iOS application.

## Why this is deferred

The current iOS app does not contain QEMU yet. Downloading Android SDK AVD packages before selecting and validating the QEMU machine model would be premature.

Android SDK system images are designed for the Android Emulator and include platform-specific files such as a kernel, ramdisk and system image. They are not universal QEMU disk images. The emulator's expected machine model and boot arguments must match.

Official references:
- https://developer.android.com/studio/run/emulator-commandline
- https://developer.android.com/training/wearables/get-started/emulator
- https://developer.android.com/training/wearables/versions/emulator/2026/10

## Optional research helper

The repository contains tools/Download-GuestImages.ps1, which can query the Android SDK package catalog on Windows. It is an optional research helper only. It does not build the iOS app, does not install Android on the iPhone, and does not create a QEMU-ready disk by itself.

Do not run it as a prerequisite to the current iOS app build.

## When guest downloads become relevant

After QEMU is integrated and a minimal ARM64 guest has booted on iPhone 7, choose an Android image that matches the exact QEMU virtual hardware and boot chain. Then evaluate the corresponding Wear OS system image. Wear OS emulator releases are available for ARM64, but a package being ARM64 does not by itself make it bootable by arbitrary QEMU configurations.
