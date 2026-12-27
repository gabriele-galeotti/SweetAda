
with System;
with Ada.Unchecked_Conversion;
with Interfaces;
with Configure;
with Definitions;
with CPU;
with ARMv8A;
with Console;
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
      CoreID      : Unsigned_8;
      C           : Character;
      Delay_Count : Integer;
      Count       : Unsigned_32;
   begin
      CoreID := ARMv8A.MPIDR_EL1_Read.Aff0;
      case CoreID is
         when 1      => C := '1'; Delay_Count := 47_000_000;
         when 2      => C := '2'; Delay_Count := 48_000_000;
         when 3      => C := '3'; Delay_Count := 49_000_000;
         when others => C := 'X'; Delay_Count := 50_000_000;
      end case;
      Count := 0;
      loop
         Mutex.Acquire (M);
         Console.Print ("Core #");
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
      -- start "application" cores --------------------------------------------
      if True then
         AP_Key := 16#AA55_AA55#;
         declare
            function To_U64 is new Ada.Unchecked_Conversion (Address, Unsigned_64);
         begin
            if Configure.NCORES > 1 then
               AP_sp (1) := To_U64 (AP_stack (1)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (1) := To_U64 (StartAP'Address);
            end if;
            if Configure.NCORES > 2 then
               AP_sp (2) := To_U64 (AP_stack (2)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (2) := To_U64 (StartAP'Address);
            end if;
            if Configure.NCORES > 3 then
               AP_sp (3) := To_U64 (AP_stack (3)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (3) := To_U64 (StartAP'Address);
            end if;
         end;
      end if;
      -------------------------------------------------------------------------
      if True then
         declare
            Delay_Count : Integer;
         begin
            Delay_Count := 50_000_000;
            loop
               Mutex.Acquire (M);
               Console.Print ("hello, SweetAda", NL => True);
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
