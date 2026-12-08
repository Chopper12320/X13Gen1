/*
 * SSDT-BATT - ThinkPad X13 Gen 1 (BIOS N2YET48W) battery fix for macOS
 *
 * The DSDT battery methods (GBIX/GBST) read the EC battery mailbox at
 * EC offsets 0xA0-0xAF through 16/32/128-bit fields. Apple's AppleACPIEC
 * cannot service EC field accesses wider than 8 bits (ECEnabler normally
 * patches this, but it is not effective on this setup), so battery data
 * reads back as static garbage (stuck at 100% / AC).
 *
 * This SSDT reimplements GBIX/GBST as ZBIX/ZBST reading the same mailbox
 * as byte pairs (always works), plus:
 *   ACPI binary patches (config.plist): GBST -> ZBST, GBIX -> ZBIX
 * so the stock _BST/_BIF/_BIX callers invoke these versions.
 *
 * Rebuild after a BIOS update: iasl SSDT-BATT.dsl
 */
DefinitionBlock ("", "SSDT", 2, "X13OC", "BATT", 0x00000001)
{
    External (\_SB.PCI0.LPCB.EC, DeviceObj)
    External (\_SB.PCI0.LPCB.EC.AC, DeviceObj)
    External (\_SB.PCI0.LPCB.EC.AC._PSR, MethodObj)
    External (\_SB.PCI0.LPCB.EC.HIID, FieldUnitObj)
    External (\_SB.PCI0.LPCB.EC.BATM, MutexObj)
    External (\_SB.PCI0.LPCB.EC.BSWR, IntObj)
    External (\_SB.PCI0.LPCB.EC.BSWA, IntObj)
    External (\_SB.PCI0.LPCB.EC.B0I0, IntObj)
    External (\_SB.PCI0.LPCB.EC.B0I1, IntObj)
    External (\_SB.PCI0.LPCB.EC.B0I2, IntObj)
    External (\_SB.PCI0.LPCB.EC.B0I3, IntObj)
    External (\_SB.PCI0.LPCB.EC.B1I0, IntObj)
    External (\_SB.PCI0.LPCB.EC.B1I1, IntObj)
    External (\_SB.PCI0.LPCB.EC.B1I2, IntObj)
    External (\_SB.PCI0.LPCB.EC.B1I3, IntObj)

    Scope (\_SB.PCI0.LPCB.EC)
    {
        OperationRegion (ECMB, EmbeddedControl, 0xA0, 0x10)
        Field (ECMB, ByteAcc, NoLock, Preserve)
        {
            BW00,   8,
            BW01,   8,
            BW02,   8,
            BW03,   8,
            BW04,   8,
            BW05,   8,
            BW06,   8,
            BW07,   8,
            BW08,   8,
            BW09,   8,
            BW0A,   8,
            BW0B,   8,
            BW0C,   8,
            BW0D,   8,
            BW0E,   8,
            BW0F,   8
        }

        Method (B1B2, 2, NotSerialized)
        {
            Return ((Arg0 | (Arg1 << 0x08)))
        }

        /* Replacement for GBIX (battery static info), byte-read version */
        Method (ZBIX, 3, Serialized)
        {
            Acquire (BATM, 0xFFFF)
            If (Arg2)
            {
                HIID = (Arg0 | One)
                Local7 = B1B2 (BW04, BW05)
                Arg1 [0x08] = Local7
                Local7 = B1B2 (BW00, BW01)
                Local7 >>= 0x0F
                Arg1 [One] = (Local7 ^ One)
                HIID = Arg0
                If (Local7)
                {
                    Local1 = (B1B2 (BW02, BW03) * 0x0A)
                }
                Else
                {
                    Local1 = B1B2 (BW02, BW03)
                }

                Arg1 [0x03] = Local1
                HIID = (Arg0 | 0x02)
                If (Local7)
                {
                    Local0 = (B1B2 (BW00, BW01) * 0x0A)
                }
                Else
                {
                    Local0 = B1B2 (BW00, BW01)
                }

                Arg1 [0x02] = Local0
                Divide (Local1, 0x14, Local2, Arg1 [0x06])
                If (Local7)
                {
                    Arg1 [0x07] = 0xC8
                }
                ElseIf (B1B2 (BW02, BW03))
                {
                    Divide (0x00030D40, B1B2 (BW02, BW03), Local2, Arg1 [0x07])
                }
                Else
                {
                    Arg1 [0x07] = Zero
                }

                Arg1 [0x05] = B1B2 (BW02, BW03)
                Local0 = B1B2 (BW0A, BW0B)
                Name (SERN, Buffer (0x06)
                {
                    "     "
                })
                Local2 = 0x04
                While (Local0)
                {
                    Divide (Local0, 0x0A, Local1, Local0)
                    SERN [Local2] = (Local1 + 0x30)
                    Local2--
                }

                Arg1 [0x11] = SERN /* \_SB_.PCI0.LPCB.EC.ZBIX.SERN */
                HIID = (Arg0 | 0x06)
                Name (BDNM, Buffer (0x10)
                {
                     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
                })
                BDNM [Zero] = BW00 /* \_SB_.PCI0.LPCB.EC.BW00 */
                BDNM [One] = BW01 /* \_SB_.PCI0.LPCB.EC.BW01 */
                BDNM [0x02] = BW02 /* \_SB_.PCI0.LPCB.EC.BW02 */
                BDNM [0x03] = BW03 /* \_SB_.PCI0.LPCB.EC.BW03 */
                BDNM [0x04] = BW04 /* \_SB_.PCI0.LPCB.EC.BW04 */
                BDNM [0x05] = BW05 /* \_SB_.PCI0.LPCB.EC.BW05 */
                BDNM [0x06] = BW06 /* \_SB_.PCI0.LPCB.EC.BW06 */
                BDNM [0x07] = BW07 /* \_SB_.PCI0.LPCB.EC.BW07 */
                BDNM [0x08] = BW08 /* \_SB_.PCI0.LPCB.EC.BW08 */
                BDNM [0x09] = BW09 /* \_SB_.PCI0.LPCB.EC.BW09 */
                BDNM [0x0A] = BW0A /* \_SB_.PCI0.LPCB.EC.BW0A */
                BDNM [0x0B] = BW0B /* \_SB_.PCI0.LPCB.EC.BW0B */
                BDNM [0x0C] = BW0C /* \_SB_.PCI0.LPCB.EC.BW0C */
                BDNM [0x0D] = BW0D /* \_SB_.PCI0.LPCB.EC.BW0D */
                BDNM [0x0E] = BW0E /* \_SB_.PCI0.LPCB.EC.BW0E */
                BDNM [0x0F] = BW0F /* \_SB_.PCI0.LPCB.EC.BW0F */
                Arg1 [0x10] = BDNM /* \_SB_.PCI0.LPCB.EC.ZBIX.BDNM */
                HIID = (Arg0 | 0x04)
                Name (BTYP, Buffer (0x04)
                {
                     0x00, 0x00, 0x00, 0x00                           // ....
                })
                BTYP [Zero] = BW00 /* \_SB_.PCI0.LPCB.EC.BW00 */
                BTYP [One] = BW01 /* \_SB_.PCI0.LPCB.EC.BW01 */
                BTYP [0x02] = BW02 /* \_SB_.PCI0.LPCB.EC.BW02 */
                BTYP [0x03] = BW03 /* \_SB_.PCI0.LPCB.EC.BW03 */
                Arg1 [0x12] = BTYP /* \_SB_.PCI0.LPCB.EC.ZBIX.BTYP */
                HIID = (Arg0 | 0x05)
                Name (BMFR, Buffer (0x10)
                {
                     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
                })
                BMFR [Zero] = BW00 /* \_SB_.PCI0.LPCB.EC.BW00 */
                BMFR [One] = BW01 /* \_SB_.PCI0.LPCB.EC.BW01 */
                BMFR [0x02] = BW02 /* \_SB_.PCI0.LPCB.EC.BW02 */
                BMFR [0x03] = BW03 /* \_SB_.PCI0.LPCB.EC.BW03 */
                BMFR [0x04] = BW04 /* \_SB_.PCI0.LPCB.EC.BW04 */
                BMFR [0x05] = BW05 /* \_SB_.PCI0.LPCB.EC.BW05 */
                BMFR [0x06] = BW06 /* \_SB_.PCI0.LPCB.EC.BW06 */
                BMFR [0x07] = BW07 /* \_SB_.PCI0.LPCB.EC.BW07 */
                BMFR [0x08] = BW08 /* \_SB_.PCI0.LPCB.EC.BW08 */
                BMFR [0x09] = BW09 /* \_SB_.PCI0.LPCB.EC.BW09 */
                BMFR [0x0A] = BW0A /* \_SB_.PCI0.LPCB.EC.BW0A */
                BMFR [0x0B] = BW0B /* \_SB_.PCI0.LPCB.EC.BW0B */
                BMFR [0x0C] = BW0C /* \_SB_.PCI0.LPCB.EC.BW0C */
                BMFR [0x0D] = BW0D /* \_SB_.PCI0.LPCB.EC.BW0D */
                BMFR [0x0E] = BW0E /* \_SB_.PCI0.LPCB.EC.BW0E */
                BMFR [0x0F] = BW0F /* \_SB_.PCI0.LPCB.EC.BW0F */
                Arg1 [0x13] = BMFR /* \_SB_.PCI0.LPCB.EC.ZBIX.BMFR */
            }
            Else
            {
                Arg1 [0x02] = 0xFFFFFFFF
                Arg1 [0x06] = Zero
                Arg1 [0x07] = Zero
                Arg1 [0x03] = 0xFFFFFFFF
            }

            Release (BATM)
            Return (Arg1)
        }

        /* Replacement for GBST (battery dynamic status), byte-read version */
        Method (ZBST, 4, Serialized)
        {
            Acquire (BATM, 0xFFFF)
            If ((Arg1 & 0x20))
            {
                Local0 = 0x02
            }
            ElseIf ((Arg1 & 0x40))
            {
                Local0 = One
            }
            Else
            {
                Local0 = Zero
            }

            If ((Arg1 & 0x07)){}
            Else
            {
                Local0 |= 0x04
            }

            If (((Arg1 & 0x07) == 0x07))
            {
                Local1 = 0xFFFFFFFF
                Local2 = 0xFFFFFFFF
                Local3 = 0xFFFFFFFF
            }
            Else
            {
                HIID = Arg0
                Local3 = B1B2 (BW0A, BW0B)
                If (Arg2)
                {
                    Local2 = (B1B2 (BW00, BW01) * 0x0A)
                }
                Else
                {
                    Local2 = B1B2 (BW00, BW01)
                }

                Local1 = B1B2 (BW08, BW09)
                If ((Local1 >= 0x8000))
                {
                    If ((Local0 & One))
                    {
                        Local1 = (0x00010000 - Local1)
                    }
                    Else
                    {
                        Local1 = Zero
                    }
                }
                ElseIf (!(Local0 & 0x02))
                {
                    Local1 = Zero
                }

                If (Arg2)
                {
                    Local1 *= Local3
                    Divide (Local1, 0x03E8, Local7, Local1)
                }
            }

            Local5 = (One << (Arg0 >> 0x04))
            BSWA |= BSWR /* \_SB_.PCI0.LPCB.EC.BSWR */
            If (((BSWA & Local5) == Zero))
            {
                Arg3 [Zero] = Local0
                Arg3 [One] = Local1
                Arg3 [0x02] = Local2
                Arg3 [0x03] = Local3
                If ((Arg0 == Zero))
                {
                    B0I0 = Local0
                    B0I1 = Local1
                    B0I2 = Local2
                    B0I3 = Local3
                }
                Else
                {
                    B1I0 = Local0
                    B1I1 = Local1
                    B1I2 = Local2
                    B1I3 = Local3
                }
            }
            Else
            {
                If (\_SB.PCI0.LPCB.EC.AC._PSR ())
                {
                    If ((Arg0 == Zero))
                    {
                        Arg3 [Zero] = B0I0 /* \_SB_.PCI0.LPCB.EC.B0I0 */
                        Arg3 [One] = B0I1 /* \_SB_.PCI0.LPCB.EC.B0I1 */
                        Arg3 [0x02] = B0I2 /* \_SB_.PCI0.LPCB.EC.B0I2 */
                        Arg3 [0x03] = B0I3 /* \_SB_.PCI0.LPCB.EC.B0I3 */
                    }
                    Else
                    {
                        Arg3 [Zero] = B1I0 /* \_SB_.PCI0.LPCB.EC.B1I0 */
                        Arg3 [One] = B1I1 /* \_SB_.PCI0.LPCB.EC.B1I1 */
                        Arg3 [0x02] = B1I2 /* \_SB_.PCI0.LPCB.EC.B1I2 */
                        Arg3 [0x03] = B1I3 /* \_SB_.PCI0.LPCB.EC.B1I3 */
                    }
                }
                Else
                {
                    Arg3 [Zero] = Local0
                    Arg3 [One] = Local1
                    Arg3 [0x02] = Local2
                    Arg3 [0x03] = Local3
                }

                If ((((Local0 & 0x04) == Zero) && ((Local2 > Zero) && 
                    (Local3 > Zero))))
                {
                    BSWA &= ~Local5
                    Arg3 [Zero] = Local0
                    Arg3 [One] = Local1
                    Arg3 [0x02] = Local2
                    Arg3 [0x03] = Local3
                }
            }

            Release (BATM)
            Return (Arg3)
        }
    }
}
