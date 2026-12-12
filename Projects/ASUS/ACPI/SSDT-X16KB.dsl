DefinitionBlock ("", "SSDT", 2, "S0IX", "X16KB", 0x00000000)
{
    External (\_SB.PEPD, DeviceObj)
    External (\_SB.PEPD.XDSM, MethodObj)
    External (\_SB.PC00.LPCB.EC0.GLID, MethodObj)
    External (\_SB.PC00.LPCB.EC0.ST8E, MethodObj)
    External (\_SB.PC00.LPCB.EC0.ST9E, MethodObj)

    Scope (\_SB.PEPD)
    {
        // Track presence separately because zero is a valid saved brightness.
        Name (KBLW, Zero)
        Name (KBLV, Zero)

        Method (_DSM, 4, Serialized)
        {
            // XDSM is the original firmware method renamed by OpenCore.
            If (LNot (_OSI ("Darwin")))
            {
                Return (XDSM (Arg0, Arg1, Arg2, Arg3))
            }

            // Only wrap Intel's low-power S0 idle firmware interface.
            If (LNotEqual (Arg0, ToUUID ("c4eb40a0-6cd2-11e2-bcfd-0800200c9a66")))
            {
                Return (XDSM (Arg0, Arg1, Arg2, Arg3))
            }

            // Function 3 is Display Off. Read the PWM once while the lid is open.
            If (LEqual (Arg2, 0x03))
            {
                If (LAnd (LNot (KBLW), LEqual (\_SB.PC00.LPCB.EC0.GLID (), One)))
                {
                    Store (\_SB.PC00.LPCB.EC0.ST8E (0x1F, Zero), Local0)
                    // Reject an error result outside the EC's eight-bit range.
                    If (LLessEqual (Local0, 0xFF))
                    {
                        Store (Local0, KBLV)
                        Store (One, KBLW)
                    }
                }
            }

            // Run the firmware handler and preserve its original return value.
            Store (XDSM (Arg0, Arg1, Arg2, Arg3), Local1)

            // Function 4 is Display On. Consume the snapshot and restore it with the lid open.
            If (LAnd (LEqual (Arg2, 0x04), KBLW))
            {
                Store (Zero, KBLW)
                If (LEqual (\_SB.PC00.LPCB.EC0.GLID (), One))
                {
                    \_SB.PC00.LPCB.EC0.ST9E (0x1F, 0xFF, KBLV)
                }
            }

            Return (Local1)
        }
    }
}
