# iPhone 7 baseline assessment

Target supplied by the project owner: **iPhone 7, iOS 15.8.8**.

## Verified starting point

- The iPhone 7 uses Apple's A10 generation hardware.
- Project Sandcastle's official status page lists experimental Android builds for iPhone 7 and iPhone 7 Plus. The project warns that Android is beta and has limited testing.
- palera1n's upstream project lists iPhone 7 among supported A8–A11 devices on iOS 15 and later.

References:
- https://projectsandcastle.org/status
- https://github.com/palera1n/palera1n

## What this means for Wear OS

This is a possible Android bring-up starting point, not a Wear OS port. Wear OS needs a compatible Android base plus watch-specific framework, system components, input/power/display integration, and services. Samsung Galaxy Watch firmware is not a drop-in image for an iPhone.

## Project milestones

1. Confirm the exact iPhone 7 variant and host computer platform.
2. Review the upstream Sandcastle support matrix and source/build requirements.
3. Establish a reproducible Android boot baseline before modifying anything for Wear OS.
4. Inventory which Wear OS components are open source and which require proprietary binaries/services.
5. Attempt a minimal Wear OS-oriented userspace only if the Android baseline is stable.

## Safety and data integrity

Treat all experimental OS work as capable of making the device temporarily unusable or causing data loss. Keep a verified backup and do not run unreviewed scripts or images from unrelated repositories. No installation or device modification has been performed by this project.

## Current result

**Feasibility: promising for an Android base; unproven for Wear OS.** No Wear OS image has been built or booted.
