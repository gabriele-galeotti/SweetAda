
with System;
with Ada.Unchecked_Conversion;
with Interfaces;
with Configure;
with Definitions;
with CPU;
with RISCV;
with Console;
with BSP;
with Goldfish;
with Time;
with Mutex;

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
   use RISCV;

   -- "application" harts

   -- PC/SP starting core values
   AP_pc : array (1 .. Configure.NHARTS - 1) of aliased MXLEN_Type
      with Import        => True,
           External_Name => "ap_pc";
   AP_sp : array (1 .. Configure.NHARTS - 1) of aliased MXLEN_Type
      with Import        => True,
           External_Name => "ap_sp";

   -- AP stack size = 4 kB
   type AP_Stack_Type is array (0 .. KiB4 - 1) of Unsigned_8
      with Alignment => 8;
   AP_stack : array (1 .. Configure.NHARTS - 1) of aliased AP_Stack_Type;

   -- AP starting stack pointer - 1
   AP_STACK_PTR_TOP : constant := AP_Stack_Type'Last;

   -- Console mutex
   M : Mutex.Semaphore_Binary := Mutex.SEMAPHORE_UNLOCKED;

   procedure StartAP;

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Package subprograms                          --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   ----------------------------------------------------------------------------
   -- StartAP
   ----------------------------------------------------------------------------
   procedure StartAP
   is
      HartID      : MXLEN_Type;
      C           : Character;
      Delay_Count : Integer;
      Count       : Unsigned_32;
   begin
      HartID := mhartid_Read;
      case HartID is
         when 1      => C := '1'; Delay_Count := 27_000_000;
         when 2      => C := '2'; Delay_Count := 28_000_000;
         when 3      => C := '3'; Delay_Count := 29_000_000;
         when others => C := 'X'; Delay_Count := 30_000_000;
      end case;
      Count := 0;
      loop
         Mutex.Acquire (M);
         Console.Print ("Hart #");
         Console.Print (C);
         Console.Print (": ");
         Console.Print (Count);
         Console.Print_NewLine;
         Mutex.Release (M);
         Count := @ + 1;
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
      end loop;
   end StartAP;

   ----------------------------------------------------------------------------
   -- Run
   ----------------------------------------------------------------------------
   procedure Run
   is
   begin
      -- start "application" harts --------------------------------------------
      if True then
         declare
            function To_MXLEN is new Ada.Unchecked_Conversion (Address, MXLEN_Type);
         begin
            if Configure.NHARTS > 1 then
               AP_sp (1) := To_MXLEN (AP_stack (1)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (1) := To_MXLEN (StartAP'Address);
            end if;
            if Configure.NHARTS > 2 then
               AP_sp (2) := To_MXLEN (AP_stack (2)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (2) := To_MXLEN (StartAP'Address);
            end if;
            if Configure.NHARTS > 3 then
               AP_sp (3) := To_MXLEN (AP_stack (3)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (3) := To_MXLEN (StartAP'Address);
            end if;
         end;
      end if;
      -------------------------------------------------------------------------
      if True then
         declare
            Delay_Count : constant := 300_000_000;
            TM          : Time.TM_Time;
         begin
            loop
               Goldfish.Time_Read (BSP.RTC_Descriptor, TM);
               Mutex.Acquire (M);
               Console.Print (
                  Prefix => "",
                  Value  => Time.Day_Of_Week (Time.NDay_Of_Week (
                     Time.MDay_Type (Natural (TM.MDay)),
                     Time.Mon_Type (Natural (TM.Mon) + 1),
                     Time.Year_Type (Natural (TM.Year) + 1_900)
                     )));
               Console.Print (Prefix => " ", Value => Natural (TM.Year) + 1_900);
               Console.Print (Prefix => "-", Value => Natural (TM.Mon) + 1);
               Console.Print (Prefix => "-", Value => Natural (TM.MDay));
               Console.Print (Prefix => " ", Value => Natural (TM.Hour));
               Console.Print (Prefix => ":", Value => Natural (TM.Min));
               Console.Print (Prefix => ":", Value => Natural (TM.Sec));
               Console.Print_NewLine;
               Mutex.Release (M);
               for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
            end loop;
         end;
      end if;
      -------------------------------------------------------------------------
      loop null; end loop;
      -------------------------------------------------------------------------
   end Run;

end Application;
