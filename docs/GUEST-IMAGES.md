# Downloading Android and Wear OS ARM64 guest images

This project does **not** store Google's large SDK images in Git. They are downloaded locally on Windows through Google's Android SDK package manager, using the SDK licenses shown to the user.

## Requirements

- Windows 10/11
- Android Studio installed from https://developer.android.com/studio/
- Internet access and enough free disk space for both images and (when exporting) temporary ZIP archives

In Android Studio, open **More Actions > SDK Manager** (or **Tools > SDK Manager** after a project is open). In the **SDK Tools** tab, enable **Android SDK Command-line Tools (latest)** and install it. The downloader uses the SDK Manager command-line tool.

## Download

1. Download this repository using **Code > Download ZIP** and extract it, or clone it with Git.
2. Open PowerShell in the extracted `WearOS-iPhone-main` folder.
3. Run:

    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
    .\tools\Download-GuestImages.ps1 -CreateTransferArchives

The script uses the stable SDK channel by default. It prints the selected Android and Wear OS ARM64 package IDs, asks the SDK Manager to show any SDK license prompts, and creates transfer ZIP files after the packages are installed. Review the displayed license terms before accepting them.

The script lists packages available from the SDK, selects the newest listed ARM64 Android image (google_apis preferred) and ARM64 Wear OS image (signed image preferred when the API level matches), asks the Android SDK Manager to present its license flow, then installs both packages.

The CreateTransferArchives option also packages each installed image directory into a ZIP so it can be transferred to the iPhone through the Files app, iCloud Drive, or another user-controlled file transfer method. This requires extra disk space. Without that option, the images remain installed in the local Android SDK directory only.

To select a different SDK folder:

    .\tools\Download-GuestImages.ps1 -SdkRoot "C:\Android\Sdk" -CreateTransferArchives

By default, the script writes a manifest to:

    %USERPROFILE%\Downloads\WearOS-iPhone-guest-images\guest-images.json

The manifest points to the installed image directories and, when requested, the transfer ZIP files.

## Import on iPhone

1. Transfer both ZIP files to the iPhone.
2. Open WearOS Runtime.
3. Tap Import Android / Wear OS packages and select both ZIP files.
4. The app copies the archives into its private Documents/GuestImages folder.

The imported packages are stored, not executed. The app still has no guest emulator or boot pipeline.

## What these downloads are — and are not

- Android and Wear OS are separate guest system-image packages.
- Current Wear OS emulator releases have ARM64 variants. Wear OS 7 is based on Android 17; the October 2026 Wear OS 7.1 Canary image is also available for ARM64.
- Starting with Wear OS 6, official emulator images are signed builds; root access and adb root are not available on those images.
- These are **Android Emulator AVD system-image packages**, not universal raw disk images. A generic QEMU/UTM machine cannot be assumed to boot them without the matching virtual hardware, kernel/ramdisk, partition layout, and emulator integrations.
- The current iOS app stores imported archives but does not unpack or execute them. It does not yet include QEMU, Android Emulator's device model, a guest boot pipeline, or a working Wear OS runtime.
- An ARM64 image matches the CPU instruction family, but does not guarantee acceptable performance on the iPhone 7 A10.

No Android or Wear OS binaries are committed to this repository. This avoids bloating Git history and avoids redistributing SDK packages outside Google's SDK license flow.

## Official references

- https://developer.android.com/training/wearables/versions/7/setup
- https://developer.android.com/training/wearables/versions/emulator/2026/10
- https://developer.android.com/tools/sdkmanager
- https://developer.android.com/training/wearables/get-started/emulator
