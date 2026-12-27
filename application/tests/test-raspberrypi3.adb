
with System;
with Ada.Unchecked_Conversion;
with Interfaces;
with Configure;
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

   -- AP trigger key
   AP_Key : aliased Unsigned_32
      with Atomic        => True,
           Import        => True,
           External_Name => "ap_key",
           Convention    => Asm;

   -- PC/SP starting core values
   AP_pc : array (1 .. Configure.NCORES - 1) of aliased Unsigned_64
      with Import        => True,
           External_Name => "ap_pc";
   AP_sp : array (1 .. Configure.NCORES - 1) of aliased Unsigned_64
      with Import        => True,
           External_Name => "ap_sp";

   -- AP core stack size = 4 kB
   type AP_Stack_Type is array (0 .. KiB16 - 1) of Unsigned_8
      with Alignment => 8;
   AP_stack : array (1 .. Configure.NCORES - 1) of aliased AP_Stack_Type;

   -- AP starting stack pointer - 1
   AP_STACK_PTR_TOP : constant := AP_Stack_Type'Last;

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
            AP_sp (1) := To_U64 (AP_stack (1)(AP_STACK_PTR_TOP)'Address) + 1;
            AP_pc (1) := To_U64 (AP1'Address);
            AP_sp (2) := To_U64 (AP_stack (2)(AP_STACK_PTR_TOP)'Address) + 1;
            AP_pc (2) := To_U64 (AP2'Address);
            AP_sp (3) := To_U64 (AP_stack (3)(AP_STACK_PTR_TOP)'Address) + 1;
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
