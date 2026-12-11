# ASUS Vivobook X1605VA Hackintosh

OpenCore for macOS Tahoe with custom ASUS device controls and built-in touchpad
support in the boot picker.

**Development EFI.** Keep a bootable recovery copy when updating.

## Included projects

- **[ASUS Control](Projects/ASUS/AsusControl)** — fan profiles, live fan speed,
  touchpad control, function-key mode and keyboard-backlight timeout in System Settings.
- **[ASUS Touchpad UEFI driver](Projects/ASUS/AsusX1605VATouchpadDxe)** — use the
  built-in touchpad in the OpenCore picker before macOS starts.

## Hardware support

For the **i5-13500H and i9-13900H** variants. ASUS Control currently targets **BIOS 305**.

| Feature | Support |
| --- | --- |
| CPU, webcam, USB | Working |
| Audio and microphone | Realtek ALC256 with custom layout 26 and SimpleHDA |
| Touchpad | ASUS ASUE1306 working in APIC mode with the VoodooI2C fork and VoodooI2CHID |
| Intel Iris Xe graphics | Uses the WhateverXe fork and [WhateverXe Graphics 0.4.6](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.6) |
| Sleep and wake | Works with `MT7902WiFi.kext` disabled |
| Wi-Fi | Disabled |
| Bluetooth | Uses separate MediaTek Bluetooth kexts |
| HDMI | Untested |
| AirDrop | Does not work |
| Fingerprint reader | Unsupported |

## Custom kext builds

Use the supplied builds and keep their existing OpenCore entries and settings when updating the EFI.

| Kext | Changes in this build |
| --- | --- |
| `AsusSMC.kext` 1.4.1 | The EFI uses the custom build from ASUS Control. It adds support for fan profiles, fan speed monitoring, touchpad control, function-key mode, and keyboard-backlight timeout. [ASUS Control driver source and build instructions](Projects/ASUS/AsusControl#build-and-install) |
| `VoodooI2C.kext` 2.9.1 | Adds a fallback for the Intel I2C1 controller (`8086:51e9`) if its interrupt fails to register. The fallback polls the controller to finish I2C transfers. The ASUE1306 touchpad uses its own APIC interrupt and `VoodooI2CHID.kext`. [VoodooI2C fork commit `5a5bd0d`](https://github.com/samuelnotfound/VoodooI2C/commit/5a5bd0da6a3ffa0365da1791b7acd0d9489c666b) |
| `AppleALC.kext` 1.9.8 | Rebuilt for the Realtek ALC256 (`10ec:0256`) with custom layout 26, created in the fork for this laptop. The build keeps the board-specific layout, platform, and pin configuration. OpenCore selects layout 26, and `SimpleHDA.kext` is part of the Tahoe audio setup. [Custom AppleALC layout 26 fork](https://github.com/samuelnotfound/AppleALC/tree/x1605va-layout26-only) |
| `WhateverXe.kext` 0.8.6 | The EFI build includes the GPU and eDP Deep Idle wake fixes, `-wex-noccs` for the compute-ring hang, and `wexpaneltype=9` for the internal panel fallback. The fork’s `main` also carries these changes on the 0.8.7 base. [EFI build source](https://github.com/samuelnotfound/WhateverXe/tree/be47aa6df88b30558d67de4280ec42ed3ad7c544) · [Fork README and patch credits](https://github.com/samuelnotfound/WhateverXe/blob/main/README.md) |

## Sleep and lid behavior

`MT7902WiFi.kext` was unstable during sleep and wake. It could hang on resume and block restart or shutdown. With the driver disabled, macOS entered Deep Idle and resumed repeatedly.

Close the lid directly while the laptop is awake to sleep, and open it to wake. If you choose **Apple menu → Sleep** first and then close the lid, the laptop can briefly wake and go back to sleep. The ASUS firmware uses one embedded-controller wake interrupt for both lid movements, so the close event can wake macOS before it can read the lid position.

## Get started

1. Disable **Secure Boot**, **Fast Boot** and **VMD** in BIOS.
2. Generate your own SMBIOS identity and enter it in `PlatformInfo → Generic` in `EFI/OC/config.plist`. The published identity fields are blank.
3. Keep a recovery EFI. Copy the OpenCore files to your EFI partition and preserve any Windows or other bootloader directories. Follow the graphics installation instructions in the [WhateverXe fork README](https://github.com/samuelnotfound/WhateverXe/blob/main/README.md).
4. Build [ASUS Control](Projects/ASUS/AsusControl#build-and-install) for device settings.

Graphics patches, the preference pane and the EFI are updated separately. Each
project's README contains its build instructions and version source.

[Credits](docs/CREDITS.md) · [License](LICENSE)
