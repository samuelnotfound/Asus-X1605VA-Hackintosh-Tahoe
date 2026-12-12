# ASUS ACPI source

The comments in each ASL file explain the firmware calls, arguments, and
OpenCore renames used by the [compiled tables](../../../EFI/OC/ACPI). The ASUS
paths and embedded-controller (EC) offsets were checked against BIOS 305.

| Source | What it does | OpenCore dependency |
| --- | --- | --- |
| [SSDT-DEEPIDLE.dsl](SSDT-DEEPIDLE.dsl) | Adds `_SB.LPS0` and `_GPE.LXEN` so macOS can select Deep Idle. S0ixStandby handles the firmware transition. | Uses the table from [S0ixStandby](https://github.com/labrouss/S0ixStandby/blob/v0.8.2/acpi/SSDT-DEEPIDLE.dsl) under its [BSD license](../../../docs/licenses/S0ixStandby.txt). |
| [SSDT-X16LID.dsl](SSDT-X16LID.dsl) | Adds a wake descriptor to the lid device for EC GPE `0x6E`. Firmware signals the same GPE for both open and close, so closing the lid after manual sleep can briefly wake macOS. | Uses the existing lid device. It adds `_PRW` directly. |
| [SSDT-X16KB.dsl](SSDT-X16KB.dsl) | Reads the keyboard-light PWM value at Display Off and restores it at Display On if the lid is open. A saved zero keeps the light off. | `PEPD._DSM` → `PEPD.XDSM`, so the wrapper can forward every request to the original firmware method. |
| [SSDT-FNKY.dsl](SSDT-FNKY.dsl) | Routes the Fn+F5 and Fn+F6 events, preserves four-step keyboard brightness, and filters the ASUS event that conflicts with Caps Lock. | `_Q0F` → `XQ0F`, `_Q12` → `XQ12`, `KBLU` → `XBLU`, and `IANE` → `XANE`. |
| [SSDT-F9LR.dsl](SSDT-F9LR.dsl) | Optional hotkey and interface for the microphone indicator on the keyboard. | This table and the paired `_Q16` → `XQ16` rename are disabled in the shipped config. |

The other tables under `EFI/OC/ACPI` provide shared ACPI compatibility and are
credited with the [EFI baseline](../../../docs/CREDITS.md). The scope names
in these sources refer to methods or devices supplied by the laptop firmware.

## Compile

From this directory, build ASL source into a separate directory with ACPICA's
`iasl`:

```sh
mkdir -p /tmp/asus-acpi-build
for table in SSDT-*.dsl; do
    iasl -p "/tmp/asus-acpi-build/${table%.dsl}" "$table" || exit 1
done
```

The shipped tables already load through [config.plist](../../../EFI/OC/config.plist).
When testing a source change, replace the matching `.aml` on a recovery USB
and retain its corresponding OpenCore renames. Use the compiled `.aml` files
in the EFI.
