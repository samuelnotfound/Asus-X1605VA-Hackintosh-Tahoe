DefinitionBlock ("", "SSDT", 2, "X1605V", "FNKEYS", 0x00000001)
{
    External (_SB_.ATKD, DeviceObj)
    External (_SB_.ATKD.IANE, MethodObj)    // 1 Arguments
    External (_SB_.ATKD.XANE, MethodObj)    // 1 Arguments
    External (_SB_.PC00.LPCB.EC0_, DeviceObj)
    External (_SB_.PC00.LPCB.EC0_.GLKB, MethodObj)    // 1 Arguments
    External (_SB_.PC00.LPCB.EC0_.ST9E, MethodObj)    // 3 Arguments
    External (_SB_.PC00.LPCB.EC0_.XBLU, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.EC0_.XQ0F, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.EC0_.XQ12, MethodObj)    // 0 Arguments

    Scope (\_SB.ATKD)
    {
        // Wrap the firmware dispatch and suppress the conflicting 0x2C event on macOS.
        Method (IANE, 1, Serialized)
        {
            If (_OSI ("Darwin"))
            {
                If ((Arg0 == 0x2C))
                {
                    Return (Zero)
                }
            }

            XANE (Arg0)
            Return (Zero)
        }
    }

    Scope (\_SB.PC00.LPCB.EC0)
    {
        // Route the Fn+F5 query to the macOS brightness-up event.
        Method (_Q0F, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                \_SB.ATKD.IANE (0x10)
            }
            Else
            {
                XQ0F ()
            }

            Return (Zero)
        }

        // Route the Fn+F6 query to the ASUS touchpad hotkey event.
        Method (_Q12, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (\_OSI ("Darwin"))
            {
                \_SB.ATKD.IANE (0x6B)
            }
            Else
            {
                XQ12 ()
            }
        }

        // Cache brightness as 0–100. Ones marks an uninitialized cache.
        Name (KBPC, Ones)
        Mutex (KBMX, 0x00)
        Method (GKPC, 0, NotSerialized)
        {
            // Return 0xFF if the keyboard light is unavailable or the lock times out.
            If (!GLKB (One))
            {
                Return (0xFF)
            }

            If (Acquire (KBMX, 0x0064))
            {
                Return (0xFF)
            }

            If ((KBPC > 0x64))
            {
                // Seed the cache from the firmware's four backlight levels.
                KBPC = (((GLKB (0x02) * 0x64) + One) / 0x03)
                If ((KBPC > 0x64))
                {
                    KBPC = Zero
                }
            }

            Local0 = KBPC /* \_SB_.PC00.LPCB.EC0_.KBPC */
            Release (KBMX)
            Return (Local0)
        }

        Method (SKPC, 1, NotSerialized)
        {
            // Accept a percent, convert it to a rounded PWM byte, and write EC register 0x1F.
            If ((Arg0 > 0x64))
            {
                Return (0xFF)
            }

            If (!GLKB (One))
            {
                Return (0xFF)
            }

            If (Acquire (KBMX, 0x0064))
            {
                Return (0xFF)
            }

            Local0 = (((Arg0 * 0xFF) + 0x32) / 0x64)
            If (ST9E (0x1F, 0xFF, Local0))
            {
                Release (KBMX)
                Return (0xFF)
            }

            // Update the cached percent only after a successful write.
            KBPC = Arg0
            Local0 = KBPC /* \_SB_.PC00.LPCB.EC0_.KBPC */
            Release (KBMX)
            Return (Local0)
        }

        // Preserve the four-step keyboard-light hotkey on macOS. Forward other OSes to XBLU.
        Method (KBLU, 0, Serialized)
        {
            If (_OSI ("Darwin"))
            {
                If (GLKB (One))
                {
                    Local0 = GKPC ()
                    If ((Local0 <= 0x64))
                    {
                        If ((Local0 < 0x21))
                        {
                            Local0 = 0x21
                        }
                        ElseIf ((Local0 < 0x43))
                        {
                            Local0 = 0x43
                        }
                        ElseIf ((Local0 < 0x64))
                        {
                            Local0 = 0x64
                        }
                        Else
                        {
                            Local0 = Zero
                        }

                        SKPC (Local0)
                    }
                }
            }
            Else
            {
                XBLU ()
            }
        }
    }
}
