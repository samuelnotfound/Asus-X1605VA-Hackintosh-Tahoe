# ASUS Vivobook X1605VA Hackintosh

![macOS](https://img.shields.io/badge/macOS-Tahoe-black?style=for-the-badge&logo=apple)
![Bootloader](https://img.shields.io/badge/Bootloader-OpenCore-1f6feb?style=for-the-badge)
![BIOS](https://img.shields.io/badge/ASUS%20Control-BIOS%20305-555555?style=for-the-badge)

OpenCore EFI for the **ASUS Vivobook X1605VA**, supporting the **Intel Core
i5-13500H** and **i9-13900H** variants on **macOS Tahoe**.

Includes Intel Iris Xe support through WhateverXe, custom audio and touchpad
drivers, and native ASUS controls in System Settings.

## 💻 Hardware

| Component | Details |
| :--- | :--- |
| **Laptop** | ASUS Vivobook X1605VA |
| **CPU** | Intel Core i5-13500H / i9-13900H |
| **Graphics** | Intel Iris Xe |
| **Audio** | Realtek ALC256 (`10ec:0256`), custom layout **26** |
| **Touchpad** | ASUS ASUE1306, I²C with APIC interrupts |
| **Wireless** | MediaTek MT7902 |
| **SMBIOS** | `MacBookPro16,2` |
| **ASUS Control profile** | X1605VA, BIOS **305** |

## 📊 Support status

| Feature | Status | Notes |
| :--- | :--- | :--- |
| CPU, webcam and USB | ✅ Working | Uses the supplied EFI configuration. |
| Intel Iris Xe graphics | ✅ Supported | WhateverXe fork + WhateverXe Graphics **0.4.6**. |
| Audio and microphone | ✅ Working | Custom AppleALC layout **26** + SimpleHDA. |
| Touchpad | ✅ Working | VoodooI2C fork + VoodooI2CHID in APIC mode. |
| Sleep and wake | ✅ Working | Deep Idle; requires `MT7902WiFi.kext` to remain disabled. |
| Bluetooth | Drivers included | Separate MediaTek Bluetooth kexts. |
| Wi-Fi | ✅  | Tested in Sequoia |
| AirDrop | ❌ Not working | — |
| Fingerprint reader | ❌ Unsupported | — |
| HDMI | ✅ Working | — |

## 🌙 Sleep and wake

**Close the lid while the laptop is awake to sleep, and open it to wake.**

Choosing **Apple menu → Sleep** and then closing the lid causes a brief wake
before the laptop sleeps again. ASUS uses the same embedded-controller wake
interrupt for both lid movements, so closing the lid can wake macOS before it
reads the closed position.


## 🧩 Included projects

| Project | Purpose |
| :--- | :--- |
| **[ASUS Control](Projects/ASUS/AsusControl)** | Fan profiles, live RPM, touchpad control, function-key mode and keyboard-backlight timeout in System Settings. |
| **[ASUS Touchpad UEFI driver](Projects/ASUS/AsusX1605VATouchpadDxe)** | Built-in touchpad support in the OpenCore picker. |

## 🔧 Custom driver builds

Use the supplied builds and preserve their OpenCore entries and settings when
updating. These builds include changes for this laptop.

| Driver | Bundled version | Changes and source |
| :--- | :--- | :--- |
| **AsusSMC** | `1.4.1` | Extended ASUS Control interface for fan profiles, RPM and input settings. [Source and build instructions](Projects/ASUS/AsusControl#build-and-install). |
| **WhateverXe** | `0.8.6` | GPU and eDP Deep Idle wake fixes, `-wex-noccs` for the compute-ring hang, and `wexpaneltype=9` for the internal panel fallback. [EFI build source](https://github.com/samuelnotfound/WhateverXe/tree/be47aa6df88b30558d67de4280ec42ed3ad7c544) · [Fork guide and credits](https://github.com/samuelnotfound/WhateverXe/blob/main/README.md). |
| **AppleALC** | `1.9.8` | Custom ALC256 layout **26**, including the board-specific layout, platform and pin configuration. Used with SimpleHDA. [Audio fork](https://github.com/samuelnotfound/AppleALC/tree/x1605va-layout26-only). |
| **VoodooI2C** | `2.9.1` | Completion-polling fallback for Intel I2C1 (`8086:51e9`) if its interrupt cannot register. The touchpad retains its own APIC interrupt through VoodooI2CHID. [Fork commit](https://github.com/samuelnotfound/VoodooI2C/commit/5a5bd0da6a3ffa0365da1791b7acd0d9489c666b). |

Sleep support uses **stock S0ixStandby `0.8.2`** and **DeepIdleInputWake `1.1.1`**.
The [annotated ACPI source](Projects/ASUS/ACPI) explains the sleep, lid wake,
keyboard backlight, and hotkey tables and their OpenCore renames.

## 🛠 BIOS settings

| Setting | Value |
| :--- | :--- |
| **Secure Boot** | Disabled |
| **Fast Boot** | Disabled |
| **Intel VMD** | Disabled |

## 🚀 Getting started

1. **Keep a recovery EFI** and apply the BIOS settings above.
2. **Generate your own SMBIOS identity** with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), using `MacBookPro16,2`. In `EFI/OC/config.plist`, fill in `SystemSerialNumber`, `MLB`, `SystemUUID` and `ROM` under **PlatformInfo → Generic**. The published identity fields are blank.
3. **Copy the OpenCore files** to your EFI partition, preserving Windows and any other bootloader directories.
4. **Install the graphics components** using the [WhateverXe fork guide](https://github.com/samuelnotfound/WhateverXe/blob/main/README.md) and [WhateverXe Graphics 0.4.6](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.6).
5. **Build and install [ASUS Control](Projects/ASUS/AsusControl#build-and-install)** for the System Settings preference pane.

The EFI, graphics package and ASUS Control pane are updated separately. Follow
each project's instructions when updating its components.

## 👏 Credits

- **[Heitorpoggi](https://github.com/Heitorpoggi/ASUS-VivoBook-16X-Hackintosh-)** — ASUS EFI baseline and README inspiration.
- **[Acidanthera](https://github.com/acidanthera)** — OpenCore, Lilu, VirtualSMC, AppleALC and other bundled components.
- **[b00t0x](https://github.com/b00t0x/WhateverXe)** — WhateverXe and Intel Iris Xe support.
- **[labrouss](https://github.com/labrouss/S0ixStandby)** — S0ixStandby and DeepIdleInputWake.
- **[hieplpvip](https://github.com/hieplpvip/AsusSMC)** — AsusSMC.
- **[MrSenaru](https://github.com/MrSenaru)** — i9-13900H testing.
- **[jigyanshu-codes](https://github.com/jigyanshu-codes)** — [ASUS-X1504ZA-AlderLake-Hackintosh](https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh) reference EFI, MT7902 [Wi-Fi](https://github.com/jigyanshu-codes/WTLWireless) and [Bluetooth](https://github.com/jigyanshu-codes/SimpleMtkBtFw) kexts.
- **[trungkiengrxer](https://github.com/trungkiengrxer/CASyncFix):** [`CASyncFix`](https://github.com/trungkiengrxer/CASyncFix) & [`SharedCacheWire`](https://github.com/trungkiengrxer/SharedCacheWire) 


[License](LICENSE)
