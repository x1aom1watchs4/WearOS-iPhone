# WearOS-iPhone

Research project: feasibility work toward running Android/Wear OS components on iPhone hardware.

## Status

**No Wear OS port exists yet.** This repository starts as a technical investigation, not a simulator or a fake watch UI.

## Important platform boundary

Wear OS is built on Android. An iPhone app cannot replace iOS, boot a different kernel, or load Samsung's watch firmware. A real port would require a supported boot chain, device-specific kernel and drivers, Android userspace integration, and licensing/availability of the required Wear OS components. Apple's normal iOS app sandbox does not provide those capabilities.

## Initial target scope

- Devices to investigate: iPhone (exact model and iOS version not yet supplied).
- Watch targets that motivate the project: Galaxy Watch4, Watch5, Watch6, Watch7.
- First milestone: identify the iPhone hardware/OS constraints and determine whether any Android userspace can be executed in a permitted environment.
- Later milestones depend on that result. No milestone will be marked complete without a reproducible build or device test.

## Repository layout

- `docs/FEASIBILITY.md` — known technical constraints and decision gates.
- `STATUS.md` — verified progress and blockers.

## What this project does not claim

- It is not Samsung firmware.
- It does not contain Wear OS source or proprietary Google/Samsung services.
- It does not currently boot Android or Wear OS.
- A visual mock-up is not considered a port.
