-----------------------------------------------------------------------------------------------------------------------
--                                                     SweetAda                                                      --
-----------------------------------------------------------------------------------------------------------------------
-- __HDS__                                                                                                           --
-- __FLN__ rpi3.adb                                                                                                  --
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

with Ada.Unchecked_Conversion;
with CPU;

package body RPI3
is

   ----------------------------------------------------------------------------
   -- Clock_Get
   ----------------------------------------------------------------------------
   function Clock_Get
      (Id : Unsigned_32)
      return Integer
   is
      type Message_Data_Type is array (0 .. 7) of Unsigned_32
         with Alignment => 16,
              Size      => 8 * 32;
      M_Data : aliased Message_Data_Type
         with Address    => System'To_Address (16#3AC00000#),
              Volatile   => True,
              Import     => True,
              Convention => Ada;
      M      : RPI3.Message_Type
         with Unreferenced => True;
      function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
   begin
      while RPI3.MAIL0_Status.Full loop CPU.NOP; end loop;
      M_Data (0) := 8 * 4;              -- total size (bytes)
      M_Data (1) := 0;                  -- response to all tag messages
      -- tag #0
      M_Data (2) := RPI3.TAG_GET_CLOCK; -- tag ID
      M_Data (3) := 8;                  -- buffer size = M_Data (5) + M_Data (6)
      M_Data (4) := 0;                  -- request/response code
      M_Data (5) := Id;                 -- value buffer
      M_Data (6) := 0;                  -- value buffer
      M_Data (7) := 0;                  -- no more tags
      RPI3.MAIL0_Write := (RPI3.PROPERTY_CHANNEL_ID, Bits.Bits_28 (Shift_Right (To_U64 (M_Data'Address), 4)));
      while RPI3.MAIL0_Status.Empty loop CPU.NOP; end loop;
      M := RPI3.MAIL0_Read;
      return Integer (M_Data (6));
   end Clock_Get;

   ----------------------------------------------------------------------------
   -- Clock_Set
   ----------------------------------------------------------------------------
   procedure Clock_Set
      (Id    : in Unsigned_32;
       Value : in Unsigned_32)
   is
      type Message_Data_Type is array (0 .. 11) of Unsigned_32
         with Alignment => 16,
              Size      => 12 * 32;
      M_Data : aliased Message_Data_Type
         with Address    => System'To_Address (16#3AC00000#),
              Volatile   => True,
              Import     => True,
              Convention => Ada;
      M      : RPI3.Message_Type
         with Unreferenced => True;
      function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
   begin
      while RPI3.MAIL0_Status.Full loop CPU.NOP; end loop;
      M_Data (0)  := 12 * 4;             -- total size (bytes)
      M_Data (1)  := 0;                  -- response to all tag messages
      -- tag #0
      M_Data (2)  := RPI3.TAG_SET_CLOCK; -- tag ID
      M_Data (3)  := 12;                 -- buffer size = M_Data (5) + M_Data (6) + M_Data (7)
      M_Data (4)  := 0;                  -- request/response code
      M_Data (5)  := Id;                 -- value buffer
      M_Data (6)  := Value;              -- value buffer
      M_Data (7)  := 1;                  -- value buffer, skip turbo
      M_Data (8)  := 0;                  -- no more tags
      M_Data (9)  := 0;                  -- no more tags
      M_Data (10) := 0;                  -- no more tags
      M_Data (11) := 0;                  -- no more tags
      RPI3.MAIL0_Write := (RPI3.PROPERTY_CHANNEL_ID, Bits.Bits_28 (Shift_Right (To_U64 (M_Data'Address), 4)));
      while RPI3.MAIL0_Status.Empty loop CPU.NOP; end loop;
      M := RPI3.MAIL0_Read;
   end Clock_Set;

   ----------------------------------------------------------------------------
   -- Voltage_Get
   ----------------------------------------------------------------------------
   function Voltage_Get
      (Id : Unsigned_32)
      return Integer
   is
      type Message_Data_Type is array (0 .. 7) of Unsigned_32
         with Alignment => 16,
              Size      => 8 * 32;
      M_Data : aliased Message_Data_Type
         with Address    => System'To_Address (16#3AC00000#),
              Volatile   => True,
              Import     => True,
              Convention => Ada;
      M      : RPI3.Message_Type
         with Unreferenced => True;
      function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
   begin
      while RPI3.MAIL0_Status.Full loop CPU.NOP; end loop;
      M_Data (0) := 8 * 4;                -- total size (bytes)
      M_Data (1) := 0;                    -- response to all tag messages
      -- tag #0
      M_Data (2) := RPI3.TAG_GET_VOLTAGE; -- tag ID
      M_Data (3) := 8;                    -- buffer size = M_Data (5) + M_Data (6)
      M_Data (4) := 0;                    -- request/response code
      M_Data (5) := Id;                   -- value buffer
      M_Data (6) := 0;                    -- value buffer
      M_Data (7) := 0;                    -- no more tags
      RPI3.MAIL0_Write := (RPI3.PROPERTY_CHANNEL_ID, Bits.Bits_28 (Shift_Right (To_U64 (M_Data'Address), 4)));
      while RPI3.MAIL0_Status.Empty loop CPU.NOP; end loop;
      M := RPI3.MAIL0_Read;
      return Integer (M_Data (6));
   end Voltage_Get;

   ----------------------------------------------------------------------------
   -- Temperature_Get
   ----------------------------------------------------------------------------
   function Temperature_Get
      (Id : Unsigned_32)
      return Integer
   is
      type Message_Data_Type is array (0 .. 7) of Unsigned_32
         with Alignment => 16,
              Size      => 8 * 32;
      M_Data : aliased Message_Data_Type
         with Address    => System'To_Address (16#3AC00000#),
              Volatile   => True,
              Import     => True,
              Convention => Ada;
      M      : RPI3.Message_Type
         with Unreferenced => True;
      function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
   begin
      while RPI3.MAIL0_Status.Full loop CPU.NOP; end loop;
      M_Data (0) := 8 * 4;                    -- total size (bytes)
      M_Data (1) := 0;                        -- response to all tag messages
      -- tag #0
      M_Data (2) := RPI3.TAG_GET_TEMPERATURE; -- tag ID
      M_Data (3) := 8;                        -- buffer size = M_Data (5) + M_Data (6)
      M_Data (4) := 0;                        -- request/response code
      M_Data (5) := Id;                       -- value buffer
      M_Data (6) := 0;                        -- value buffer
      M_Data (7) := 0;                        -- no more tags
      RPI3.MAIL0_Write := (RPI3.PROPERTY_CHANNEL_ID, Bits.Bits_28 (Shift_Right (To_U64 (M_Data'Address), 4)));
      while RPI3.MAIL0_Status.Empty loop CPU.NOP; end loop;
      M := RPI3.MAIL0_Read;
      return Integer (M_Data (6));
   end Temperature_Get;

end RPI3;
