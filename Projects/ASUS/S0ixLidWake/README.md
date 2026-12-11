# X1605VA lid-close wake experiment

**Experimental, BIOS 305 only; not hardware validated.** This is a separate
test build. The repository's working EFI and normal S0ixStandby build are unchanged.

The target is menu Sleep -> close lid -> remain asleep -> open lid -> wake.
ASUS uses EC query `_Q80` for both movements, so ignoring event `80` outright
would lose wake-on-open. An ordinary `_Q80` SSDT runs after the CPU has already
resumed and cannot prevent that initial wake.

This builds the installed S0ixStandby 0.8.2 base, backports the upstream
experimental EC-filter implementation from commit `4271bc9`, and adds an
opt-in X1605VA lid-position check. Keep `SSDT-X16LID.aml` enabled.

## Implementation and limits

At the early active action, with interrupts disabled and other CPUs stopped:

1. Power-button, RTC, other armed GPEs and non-lid EC events allow normal wake.
2. For `_Q80`, reproduce the firmware's read-only `STE0(1)` / `ECAC` get-pin
   transaction, using SMI `0x9c` on port `0xb2`. Only a confirmed `0` (closed)
   can be consumed. `1` (open), invalid replies, EC timeouts, incomplete queues
   and profile failures allow normal wake.
3. A consumed close event returns to the upstream MWAIT loop before DSM exit,
   GPU restart and keyboard resume. There is no lid-edge counting or parity guess.
4. Consumed EC methods are replayed once after the eventual real wake, as in
   upstream, so firmware state can be refreshed.

The mailbox address comes from this boot's `\_SB.EGBF`; no physical address
is copied from another system. The native AML methods, mailbox layout, SMI
region, OEM/table identity, table length and EC wiring must match. All 16
mailbox bytes are restored after each query. No fan, LED or GPIO control command
is sent. No AML evaluation or lock is attempted with interrupts disabled.

**Calling this firmware SMI at this early resume stage is unverified and could
hang the machine, despite being the same read request used by `_LID` normally.**
The checks and successful compilation do not establish that this timing is safe.
Use a recovery/USB EFI for tests and retain the working boot entry.

## Build

On macOS with Xcode Command Line Tools:

```sh
python3 build.py
```

GitHub Actions builds and signs Release and Debug test artifacts. This script
does not load a driver, modify an EFI, change NVRAM or install anything.
The kext retains upstream identity/version; `ASUS lid filter revision = 1`
and its embedded `ASUS-LID-BUILD.json` identify this experiment.

## Test in two stages

First use the Debug kext in a recovery/USB EFI, replacing only its S0ixStandby
copy. Keep your normal settings, including the power-button wake flag. Do not
add event `80` to an ignore list.

1. Add **`-s0ixasuslidprobe`**. This checks position but suppresses no lid event.
   Reproduce menu Sleep -> close -> wait -> open. After wake, run:

   ```sh
   ioreg -r -c S0ixStandby -l -w0 | grep -E 'ASUS lid|EC filter'
   ```

   `ASUS lid closed` and `ASUS lid open` must both increment on their respective
   movements, `ASUS lid errors` must stay zero, and the profile must not say
   `off`. Last state is `0` unknown, `1` closed, `2` open. Stop if it hangs,
   reports wrong positions, or the checks fail; do not proceed to filtering.

2. Only after probe validation, replace that argument with **`-s0ixasuslid`**.
   Test menu Sleep -> close -> remain asleep -> open -> wake; direct lid-close
   sleep -> open -> wake; and power-button wake. Repeat on AC and battery, and
   with fast close/open movements. Caps Lock light and fan behavior require
   physical observation. A CPU interrupt may still occur internally; the goal
   is to prevent the normal system/device resume for a closed-lid event.

Remove either argument to restore the original 0.8.2 behavior of this build.
Use the original kext/EFI if any other sleep or wake behavior regresses.

## Validation performed automatically

Userspace tests cover the exact request, complete mailbox restoration,
bounded firmware retries, invalid replies, repeated close events followed by
open, unknown-state wake, probe mode and rejection of mismatched firmware.
CI compiles both configurations, checks Intel kext format/imports and verifies
ad-hoc signatures. No CI job executes an SMI or tests a physical lid.

## Sources and license

- [S0ixStandby 0.8.2](https://github.com/labrouss/S0ixStandby/tree/1ed6a2aa4d1c51d93448cf51fde4c72ad26a8656), BSD-3-Clause.
- [Upstream EC filter](https://github.com/labrouss/S0ixStandby/commit/4271bc9dd6a80d167fc214a8173517fdbead2db0), by the S0ixStandby authors and keenerdavid18, with its documented EOI/MWAIT attribution to vikenzo196's S0ixSleep.
- ASUS query contract from the X1605VA BIOS 305 native lid methods. No complete
  firmware tables, private identifiers or machine diagnostics are published.

The upstream BSD license accompanies the source and generated kexts. Added
profile, protocol tests and build scripts are BSD-3-Clause.
