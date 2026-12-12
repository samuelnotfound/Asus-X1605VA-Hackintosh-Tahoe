// Use the lid device and EC wake routing supplied by ASUS BIOS 305.
DefinitionBlock ("", "SSDT", 2, "S0IX", "X16LID", 0x00000000)
{
    External (_SB_.PC00.LPCB.EC0_.LID_, DeviceObj)

    Scope (\_SB.PC00.LPCB.EC0.LID)
    {
        Method (_PRW, 0, NotSerialized)  // _PRW: Power Resources for Wake
        {
            If (_OSI ("Darwin"))
            {
                Return (Package (0x02)
                {
                    0x6E, // EC wake GPE shared by both directions of lid travel.
                    0x03  // Advertise wake support through ACPI sleep state S3.
                })
            }

            // The non-Darwin path advertises this GPE only at S0.
            Return (Package (0x02)
            {
                0x6E,
                Zero
            })
        }
    }
}
