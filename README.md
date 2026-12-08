# ASUS Vivobook X1605VA — Hackintosh (macOS Tahoe)

An OpenCore configuration and a collection of hardware-specific drivers and utilities for experimenting with macOS on the **ASUS Vivobook 16 X1605VA**.

This repository is centered on the **Intel Core i5-13500H** configuration with **Intel Iris Xe Graphics (8086:A7A0)**. It also contains community testing and device-specific projects for other X1605VA hardware variants.

> [!WARNING]
> **This is a hardware-specific development project, not a universal, ready-to-install EFI.** The configuration may need changes for your BIOS revision, exact hardware, and macOS version. Back up your existing EFI and keep a separate bootable recovery option before testing anything. Do not copy this EFI to another laptop model.

## Current compatibility

The table below describes the status of this repository's configuration. “Reported working” does not guarantee that every revision or installation will behave the same way.

| Component | Status | Notes |
| --- | --- | --- |
| Intel Core i5-13500H | Reported working | Primary configuration documented here. |
| Intel Iris Xe (8086:A7A0) | **Not fully working** | WhateverXe is included, but native graphics acceleration is not confirmed on the primary configuration. The internal eDP panel has an unresolved display profile and may remain on the firmware framebuffer. |
| Audio and microphone | Reported working | Uses the included AppleALC and device-specific configuration. |
| Internal touchpad | Reported working | macOS support uses the included VoodooI2C components. |
| OpenCore picker touchpad | Beta | Separate UEFI driver; see its project documentation and validation warning below. |
| Webcam and USB | Reported working | Verify the USB map and attached devices on your own unit. |
| MT7902 Wi-Fi | Experimental / unstable | The repository includes the MT7902 driver. Do not assume feature parity with a natively supported Wi-Fi card. |
| Bluetooth | Experimental / unstable | Uses the bundled MediaTek Bluetooth components. |
| Sleep and HDMI | Untested | No compatibility guarantee. |
| Fingerprint reader | Unsupported | No working implementation is provided. |

The current EFI includes **WhateverXe.kext 0.8.7**. Its presence does not mean graphics acceleration is working. Do not update it independently of the matching graphics setup; the checked-in OpenCore configuration explicitly marks this kext as **DO NOT UPDATE**.

The i9-13900H variant has community testing credited in [CREDITS](docs/CREDITS.md). That should not be taken as a guarantee that every i9 configuration is supported.

## What's in this repository

| Path | Description |
| --- | --- |
| [`EFI/`](EFI/) | OpenCore configuration, ACPI tables, drivers, kexts, and picker resources. |
| [`Projects/ASUS/AsusControl/`](Projects/ASUS/AsusControl/) | Native macOS preference pane for ASUS-specific controls such as fan profiles, fan speed, touchpad settings, function-key mode, and keyboard-backlight timeout. |
| [`Projects/ASUS/AsusX1605VATouchpadDxe/`](Projects/ASUS/AsusX1605VATouchpadDxe/) | Beta UEFI driver that adds the built-in touchpad as a pointer in the OpenCore picker. |
| [`Projects/ASUS/X1605VAAssistant/`](Projects/ASUS/X1605VAAssistant/) | Older menu-bar utility for laptop hotkeys and hardware controls. **Deprecated.** |
| [`docs/CREDITS.md`](docs/CREDITS.md) | Upstream projects, contributors, and patch references. |

### ASUS Control

[ASUS Control](Projects/ASUS/AsusControl/) puts supported laptop controls in **System Settings**. The project documentation lists its supported controls, requirements, build steps, and removal instructions.

- Current pane version: **1.1.2**
- Hardware target: **X1605VA with BIOS 305**
- Requires the matching extended AsusSMC driver, along with Lilu and VirtualSMC.
- Its project status currently notes that policy and UI validation are pending.

Read the [ASUS Control README](Projects/ASUS/AsusControl/README.md) before building or installing it. Do not assume that copying the preference pane alone is sufficient.

### OpenCore picker touchpad driver

[AsusX1605VATouchpadDxe](Projects/ASUS/AsusX1605VATouchpadDxe/) is a **beta** x64 UEFI driver for the built-in ELAN touchpad. Its documentation describes the tested device and the required OpenCore entry.

On the tested setup, `LoadEarly = true` was required for picker input. The project notes that OpenCore 1.0.8's `ocvalidate` reports this setting for the custom driver. Read the driver README and understand that warning before enabling it.

## Before you use the EFI

1. **Confirm your hardware.** Check the CPU, iGPU device ID, Wi-Fi card, touchpad, BIOS revision, and other devices. The X1605VA name alone does not guarantee identical hardware.
2. **Back up your current EFI.** Keep a known-good copy somewhere outside the EFI partition and make sure you can boot from recovery media.
3. **Generate your own SMBIOS identity.** The checked-in configuration uses `MacBookPro16,2` as its `SystemProductName`, but its serial number, MLB, system UUID, and ROM fields are blank. Generate values for your own installation; never reuse another person's identifiers.
4. **Review the configuration.** Inspect `EFI/OC/config.plist`, the ACPI tables, drivers, kexts, boot arguments, and device properties. Remove or adjust entries that do not match your hardware and macOS version.
5. **Validate before booting.** Use `ocvalidate` that matches the OpenCore version you are using. Resolve configuration errors and understand any warnings from custom drivers before proceeding.
6. **Test incrementally.** Change one thing at a time and keep a record of changes so you can revert a failed boot.

This repository provides an EFI configuration and related projects; it is **not a complete, step-by-step macOS installation guide**. A successful boot does not mean every device, power state, or graphics feature is working.

## Maintenance and project status

Some components are experimental, deprecated, or no longer being actively validated on every hardware and macOS revision. Treat the checked-in files as a reference point, not as a promise of ongoing support. Check each project's README for its own requirements and status before using it.

For problems, include your exact X1605VA variant, CPU, iGPU device ID, BIOS version, macOS version, OpenCore version, and a relevant log or screenshot. Reports that distinguish a confirmed regression from an untested feature are especially useful.

## Credits and license

This work builds on existing Hackintosh projects, upstream kexts, and community research. See [CREDITS](docs/CREDITS.md) for acknowledgements and source references.

See the repository [LICENSE](LICENSE) and the licenses in individual project directories. Review upstream licenses before redistributing bundled components.
