
with System;
with Ada.Unchecked_Conversion;
with Interfaces;
with Definitions;
with Core;
with CPU;
with ARMv8A;
with RPI3;
with Mutex;
with Console;

package body Application
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Local declarations                           --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   use System;
   use Interfaces;
   use Definitions;

   -- "application" cores

   AP_Key : aliased Unsigned_32
      with Atomic        => True,
           Export        => True,
           External_Name => "ap_key",
           Convention    => Asm;

   type AP_x_Type is array (0 .. 3) of Unsigned_64
      with Pack       => True,
           Convention => Asm;

   AP_sp : aliased AP_x_Type := [0, 0, 0, 0]
      with Export        => True,
           External_Name => "ap_sp";
   AP_pc : aliased AP_x_Type := [0, 0, 0, 0]
      with Export        => True,
           External_Name => "ap_pc";

   -- AP core stack size = 4 kB
   SP1 : aliased array (0 .. KiB4 - 1) of Unsigned_8
      with Alignment      => 8,
           Linker_Section => ".bss_threadstacks";
   SP2 : aliased array (0 .. KiB4 - 1) of Unsigned_8
      with Alignment      => 8,
           Linker_Section => ".bss_threadstacks";
   SP3 : aliased array (0 .. KiB4 - 1) of Unsigned_8
      with Alignment      => 8,
           Linker_Section => ".bss_threadstacks";

   -- Console mutex
   M : Mutex.Semaphore_Binary := Mutex.SEMAPHORE_UNLOCKED;

   procedure AP1;

   procedure AP2;

   procedure AP3;

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Package subprograms                          --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   ----------------------------------------------------------------------------
   -- AP1
   ----------------------------------------------------------------------------
   procedure AP1
   is
      -- Delay_Count : constant := 10_000_000;
      Delay_Count : constant := 1_000_000_000;
   begin
      while True loop
         Mutex.Acquire (M); -- acquire console mutex
         -- dump informations from GPU side
         Console.Print ("---------------------------", NL => True);
         Console.Print (Prefix => "Clock (CORE):     ", Value => RPI3.Clock_Get (RPI3.CLOCK_CORE_ID), NL => True);
         Console.Print (Prefix => "Clock (ARM):      ", Value => RPI3.Clock_Get (RPI3.CLOCK_ARM_ID), NL => True);
         Console.Print (Prefix => "Clock (UART):     ", Value => RPI3.Clock_Get (RPI3.CLOCK_UART_ID), NL => True);
         Console.Print (Prefix => "Voltage (CORE):   ", Value => RPI3.Voltage_Get (RPI3.VOLTAGE_CORE_ID), NL => True);
         Console.Print (Prefix => "Voltage (SDRAMC): ", Value => RPI3.Voltage_Get (RPI3.VOLTAGE_SDRAMC_ID), NL => True);
         Console.Print (Prefix => "Voltage (SDRAMP): ", Value => RPI3.Voltage_Get (RPI3.VOLTAGE_SDRAMP_ID), NL => True);
         Console.Print (Prefix => "Voltage (SDRAMI): ", Value => RPI3.Voltage_Get (RPI3.VOLTAGE_SDRAMI_ID), NL => True);
         Console.Print (Prefix => "Temperature:      ", Value => RPI3.Temperature_Get (RPI3.TEMPERATURE_ID), NL => True);
         Mutex.Release (M); -- release console mutex
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
      end loop;
   end AP1;

   ----------------------------------------------------------------------------
   -- AP2
   ----------------------------------------------------------------------------
   procedure AP2
   is
      -- Delay_Count : constant := 3_000_000;
      Delay_Count : constant := 1_000_000_000;
      Count       : Unsigned_32;
   begin
      Count := 0;
      while True loop
         Count := @ + 1;
         Mutex.Acquire (M); -- acquire console mutex
         Console.Print ("---------------", NL => True);
         Console.Print (Prefix => "Count: ", Value => Count, NL => True);
         Mutex.Release (M); -- release console mutex
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
      end loop;
   end AP2;

   ----------------------------------------------------------------------------
   -- AP3
   ----------------------------------------------------------------------------
   procedure AP3
   is
      Delay_Count : constant := 30_000_000;
   begin
      while True loop
         -- GPIO06 ON
         RPI3.GPSET0 := (SET6 => True, others => False);
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
         -- GPIO06 OFF
         RPI3.GPCLR0 := (CLR6 => True, others => False);
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
      end loop;
   end AP3;

   ----------------------------------------------------------------------------
   -- Run
   ----------------------------------------------------------------------------
   procedure Run
   is
   begin
      -- start "application" cores --------------------------------------------
      if True then
         AP_Key := 16#AA55_AA55#;
         declare
            function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
         begin
            AP_sp (1) := To_U64 (SP1 (SP1'Last)'Address) + 1;
            AP_pc (1) := To_U64 (AP1'Address);
            AP_sp (2) := To_U64 (SP2 (SP2'Last)'Address) + 1;
            AP_pc (2) := To_U64 (AP2'Address);
            AP_sp (3) := To_U64 (SP3 (SP3'Last)'Address) + 1;
            AP_pc (3) := To_U64 (AP3'Address);
         end;
      end if;
      -------------------------------------------------------------------------
      while True loop
         ARMv8A.WFI;
      end loop;
      -------------------------------------------------------------------------
      loop null; end loop;
      -------------------------------------------------------------------------
   end Run;

end Application;
