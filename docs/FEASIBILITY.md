# Feasibility notes

## What a genuine port entails

A bootable Wear OS port is not just an APK or a collection of screens. It needs, at minimum:

1. A boot path that can load a non-iOS kernel.
2. A kernel configuration and drivers for the exact iPhone model.
3. An Android-compatible hardware abstraction layer (HAL) and userspace.
4. Working display, touch, storage, power, audio, networking, and security integration.
5. Wear OS-specific components. Some Google and Samsung components are proprietary and are not available as ordinary open-source source code.

## iPhone constraints

On a stock iPhone, third-party apps run inside iOS and cannot replace the operating system or boot a second OS. A virtual machine route is also not a general iOS app capability. Any research beyond that boundary depends on the exact device, iOS build, and the available low-level boot/hardware research for that model.

## Decision gate

Before writing device-specific boot code, record:

- Exact iPhone model (for example, iPhone 12 mini / iPhone 13 / iPhone 14 Pro).
- Exact iOS version and build.
- Whether the device is stock or has an authorized research/jailbreak environment.

Until those are known, device-specific code would be guesswork and would not constitute a working port.

## First practical milestone

Build a device inventory and compatibility matrix, then select a technically supported execution path. Do not claim boot, drivers, or Wear OS functionality until each is tested on hardware.
