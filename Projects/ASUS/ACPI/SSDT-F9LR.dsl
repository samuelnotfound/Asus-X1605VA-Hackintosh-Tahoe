// Optional microphone LED relay. Its table and _Q16 rename are disabled in this EFI.
DefinitionBlock ("", "SSDT", 2, "X1605V", "MICLED", 0x00000001)
{
    External (_SB_.GGOV, MethodObj)    // 1 Arguments
    External (_SB_.PC00.LPCB.EC0_, DeviceObj)
    External (_SB_.PC00.LPCB.EC0_.XQ16, MethodObj)    // 0 Arguments
    External (_SB_.SGOV, MethodObj)    // 2 Arguments

    // Expose the LED interface to the macOS helper under ASUSF901.
    Device (F9LR)
    {
        Name (_HID, "ASUSF901")  // _HID: Hardware ID
        Name (_UID, One)  // _UID: Unique ID
        Method (_STA, 0, NotSerialized)  // _STA: Status
        {
            If (_OSI ("Darwin"))
            {
                Return (0x0F)
            }

            Return (Zero)
        }

        // Read or set the microphone indicator through the firmware's GGOV and SGOV methods.
        Method (GLED, 0, Serialized)
        {
            Return (\_SB.GGOV (0x09020007))
        }

        Method (SLED, 1, Serialized)
        {
            If ((Arg0 > One))
            {
                Return (0xFF)
            }

            \_SB.SGOV (0x09020007, Arg0)
            Return (\_SB.GGOV (0x09020007))
        }
    }

    Scope (\_SB.PC00.LPCB.EC0)
    {
        // Toggle the indicator for the macOS hotkey. Other OSes run the original XQ16.
        Method (_Q16, 0, Serialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                If (\_SB.GGOV (0x09020007))
                {
                    \_SB.SGOV (0x09020007, Zero)
                }
                Else
                {
                    \_SB.SGOV (0x09020007, One)
                }
            }
            Else
            {
                XQ16 ()
            }
        }
    }
}
