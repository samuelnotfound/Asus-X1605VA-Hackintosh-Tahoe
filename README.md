# ASUS Vivobook X1605VA Hackintosh

OpenCore configuration for the ASUS Vivobook X1605VA tested on macOS Sequoia and Tahoe, with custom ASUS device
controls and touchpad support in the OpenCore picker.

## Included projects

- **[ASUS Control](Projects/ASUS/AsusControl)** — fan profiles, live fan speed,
  touchpad control, function-key mode and keyboard-backlight timeout in System Settings.
- **[ASUS Touchpad UEFI driver](Projects/ASUS/AsusX1605VATouchpadDxe)** — use the
  built-in touchpad in the OpenCore picker before macOS starts.

## Hardware support

For the **i5-13500H and i9-13900H** variants. ASUS Control currently targets **BIOS 305**.

| Feature | Support |
| --- | --- |
| CPU, audio, microphone, touchpad, webcam, USB | Working |
| Intel Iris Xe graphics | Install [WhateverXe Graphics](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.6) 0.4.6, and stay on WhateverXe.kext 0.8.7.|
| Sleep, HDMI, Airdrop | Not working |
| MT7902 Wi-Fi, Bluetooth | Working (unstable). [Wi-Fi](https://github.com/jacksproject/MT7902-WiFi-Kext/actions/runs/45699785034) and [Bluetooth](https://github.com/jigyanshu-codes/SimpleMtkBtFw/releases/tag/v1.1.1) drivers. |
| Fingerprint reader | Unsupported |


[Credits](docs/CREDITS.md) · [License](LICENSE)
