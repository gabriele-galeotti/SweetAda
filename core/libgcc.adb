-----------------------------------------------------------------------------------------------------------------------
--                                                     SweetAda                                                      --
-----------------------------------------------------------------------------------------------------------------------
-- __HDS__                                                                                                           --
-- __FLN__ libgcc.adb                                                                                                --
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

pragma Warnings (Off, "* is not referenced");

with Bits;

package body LibGCC
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Local declarations                           --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   use type GCC.Types.SI_Type;
   use type GCC.Types.USI_Type;
   use type GCC.Types.DI_Type;
   use type GCC.Types.UDI_Type;

   BigEndian    renames Bits.BigEndian;
   LittleEndian renames Bits.LittleEndian;
   BE_ByteOrder renames Bits.BE_ByteOrder;
   LE_ByteOrder renames Bits.LE_ByteOrder;
   HI64         renames Bits.H64_32_IDX;
   LO64         renames Bits.L64_32_IDX;

   type UHI_2 is array (0 .. 1) of GCC.Types.UHI_Type
      with Alignment   => GCC.Types.USI_Type'Alignment,
           Object_Size => GCC.Types.USI_Type'Object_Size;

   type USI_2 is array (0 .. 1) of GCC.Types.USI_Type
      with Alignment   => GCC.Types.UDI_Type'Alignment,
           Object_Size => GCC.Types.UDI_Type'Object_Size;

   procedure UMul32x32
      (M1 : in     GCC.Types.USI_Type;
       M2 : in     GCC.Types.USI_Type;
       RH :    out GCC.Types.USI_Type;
       RL :    out GCC.Types.USI_Type);

   function UMulSIDI3
      (M1 : GCC.Types.USI_Type;
       M2 : GCC.Types.USI_Type)
      return GCC.Types.UDI_Type;

   function UDivModSI4
      (N : GCC.Types.USI_Type;
       D : GCC.Types.USI_Type;
       M : Boolean)
      return GCC.Types.USI_Type;

   function UDivModDI4
      (N : in     GCC.Types.UDI_Type;
       D : in     GCC.Types.UDI_Type;
       R : in out GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type;

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Package subprograms                          --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   ----------------------------------------------------------------------------
   -- BswapSI2
   ----------------------------------------------------------------------------
   function BswapSI2
      (V : GCC.Types.SI_Type)
      return GCC.Types.SI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- BswapDI2
   ----------------------------------------------------------------------------
   function BswapDI2
      (V : GCC.Types.DI_Type)
      return GCC.Types.DI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- AddDI3
   ----------------------------------------------------------------------------
   function AddDI3
      (A1 : GCC.Types.UDI_Type;
       A2 : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- SubDI3
   ----------------------------------------------------------------------------
   function SubDI3
      (A1 : GCC.Types.UDI_Type;
       A2 : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- NegDI2
   ----------------------------------------------------------------------------
   function NegDI2
      (Value : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UMul32x32
   ----------------------------------------------------------------------------
   procedure UMul32x32
      (M1 : in     GCC.Types.USI_Type;
       M2 : in     GCC.Types.USI_Type;
       RH :    out GCC.Types.USI_Type;
       RL :    out GCC.Types.USI_Type)
   is
   separate;

   ----------------------------------------------------------------------------
   -- UMulSIDI3
   ----------------------------------------------------------------------------
   function UMulSIDI3
      (M1 : GCC.Types.USI_Type;
       M2 : GCC.Types.USI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- MulSI3
   ----------------------------------------------------------------------------
   function MulSI3
      (M1 : GCC.Types.USI_Type;
       M2 : GCC.Types.USI_Type)
      return GCC.Types.USI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- MulDI3
   ----------------------------------------------------------------------------
   function MulDI3
      (M1 : GCC.Types.UDI_Type;
       M2 : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UDivModSI4
   ----------------------------------------------------------------------------
   function UDivModSI4
      (N : GCC.Types.USI_Type;
       D : GCC.Types.USI_Type;
       M : Boolean)
      return GCC.Types.USI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- DivSI3
   ----------------------------------------------------------------------------
   function DivSI3
      (N : GCC.Types.SI_Type;
       D : GCC.Types.SI_Type)
      return GCC.Types.SI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- ModSI3
   ----------------------------------------------------------------------------
   function ModSI3
      (N : GCC.Types.SI_Type;
       D : GCC.Types.SI_Type)
      return GCC.Types.SI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UDivSI3
   ----------------------------------------------------------------------------
   function UDivSI3
      (N : GCC.Types.USI_Type;
       D : GCC.Types.USI_Type)
      return GCC.Types.USI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UModSI3
   ----------------------------------------------------------------------------
   function UModSI3
      (N : GCC.Types.USI_Type;
       D : GCC.Types.USI_Type)
      return GCC.Types.USI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UDivModDI4
   ----------------------------------------------------------------------------
   function UDivModDI4
      (N : in     GCC.Types.UDI_Type;
       D : in     GCC.Types.UDI_Type;
       R : in out GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- DivDI3
   ----------------------------------------------------------------------------
   function DivDI3
      (N : GCC.Types.DI_Type;
       D : GCC.Types.DI_Type)
      return GCC.Types.DI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- ModDI3
   ----------------------------------------------------------------------------
   function ModDI3
      (N : GCC.Types.DI_Type;
       D : GCC.Types.DI_Type)
      return GCC.Types.DI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UDivDI3
   ----------------------------------------------------------------------------
   function UDivDI3
      (N : GCC.Types.UDI_Type;
       D : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UModDI3
   ----------------------------------------------------------------------------
   function UModDI3
      (N : GCC.Types.UDI_Type;
       D : GCC.Types.UDI_Type)
      return GCC.Types.UDI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- CmpDI2
   ----------------------------------------------------------------------------
   function CmpDI2
      (A : GCC.Types.DI_Type;
       B : GCC.Types.DI_Type)
      return GCC.Types.SI_Type
   is
   separate;

   ----------------------------------------------------------------------------
   -- UCmpDI2
   ----------------------------------------------------------------------------
   function UCmpDI2
      (A : GCC.Types.UDI_Type;
       B : GCC.Types.UDI_Type)
      return GCC.Types.SI_Type
   is
   separate;

end LibGCC;
