// From S0ixStandby. Copyright (c) 2026, The S0ixStandby Authors.
// SPDX-License-Identifier: BSD-3-Clause
DefinitionBlock ("", "SSDT", 2, "S0IX", "DEEPIDLE", 0x00001000)
{
    Scope (\_SB)
    {
        // Advertise the system-side Deep Idle capability to AppleACPIPlatform.
        Method (LPS0, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Debug = "S0IX: \\_SB.LPS0 evaluated"
                Return (One)
            }

            Return (Zero)
        }
    }

    Scope (\_GPE)
    {
        // Advertise the matching GPE-side capability. Return zero for other OSes.
        Method (LXEN, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Debug = "S0IX: \\_GPE.LXEN evaluated"
                Return (One)
            }

            Return (Zero)
        }
    }
}
