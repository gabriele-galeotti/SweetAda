-----------------------------------------------------------------------------------------------------------------------
--                                                     SweetAda                                                      --
-----------------------------------------------------------------------------------------------------------------------
-- __HDS__                                                                                                           --
-- __FLN__ crc32.ads                                                                                                 --
-- __DSC__                                                                                                           --
-- __HSH__ e69de29bb2d1d6434b8b29ae775ad8c2e48c5391                                                                  --
-- __HDE__                                                                                                           --
-----------------------------------------------------------------------------------------------------------------------
-- Copyright (C) 2020-2026 Gabriele Galeotti                                                                         --
--                                                                                                                   --
-- SweetAda web page: http://sweetada.org                                                                            --
-- contact address: gabriele.galeotti@sweetada.org                                                                   --
-- This work is licensed under the terms of the MIT License.                                                         --
-- Please consult the LICENSE.txt file located in the top-level directory.                                           --
-----------------------------------------------------------------------------------------------------------------------

with Interfaces;
with Bits;

package CRC32
   with Pure => True
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                               Public part                              --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   -- NAME:   CRC-32 (ISO/IEC/IEEE 802-3 (Ethernet), PKZip, FDDI, ZMODEM)
   -- WIDTH:  32
   -- POLY:   x^32 + x^26 + x^23 + x^22 + x^16 + x^12 + x^11 +
   --         x^10 + x^8  + x^7  + x^5  + x^4  + x^2  + x    + 1 = (1)04C11DB7
   -- INIT:   FFFFFFFF
   -- REFIN:  TRUE
   -- REFOUT: TRUE
   -- XOROUT: FFFFFFFF
   -- CHECK:  CBF43926 (data buffer ASCII string = "123456789")

   function Initialize
      return Interfaces.Unsigned_32
      with Inline => True;

   function Update
      (Value : Interfaces.Unsigned_32;
       Item  : Interfaces.Unsigned_8)
      return Interfaces.Unsigned_32
      with Inline => True;

   function Compute
      (Value : Interfaces.Unsigned_32;
       Data  : Bits.Byte_Array)
      return Interfaces.Unsigned_32
      with Inline => True;

   function Finalize
      (Value : Interfaces.Unsigned_32)
      return Interfaces.Unsigned_32
      with Inline => True;

end CRC32;
