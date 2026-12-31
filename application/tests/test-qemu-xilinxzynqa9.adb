
with System;
with Ada.Unchecked_Conversion;
with Interfaces;
with Configure;
with Definitions;
with CPU;
with ARMv7A;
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

   -- PC/SP starting core values
   AP_pc : array (1 .. Configure.NCORES - 1) of aliased Unsigned_32
      with Import        => True,
           External_Name => "ap_pc";
   AP_sp : array (1 .. Configure.NCORES - 1) of aliased Unsigned_32
      with Import        => True,
           External_Name => "ap_sp";

   -- AP stack size = 4 kB
   type AP_Stack_Type is array (0 .. KiB4 - 1) of Unsigned_8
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
      Count       : Unsigned_32;
      Delay_Count : constant Integer := 30_000_000;
   begin
      CoreID := ARMv7A.MPIDR_Read.Aff0;
      case CoreID is
         when 1      => C := '1';
         when others => C := 'X';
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
         for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
         Count := @ + 1;
      end loop;
   end StartAP;

   ----------------------------------------------------------------------------
   -- Run
   ----------------------------------------------------------------------------
   procedure Run
   is
   begin
      -------------------------------------------------------------------------
      if True then
         declare
            function To_U32 is new Ada.Unchecked_Conversion (Address, Unsigned_32);
         begin
            if Configure.NCORES > 1 then
               AP_sp (1) := To_U32 (AP_stack (1)(AP_STACK_PTR_TOP)'Address) + 1;
               AP_pc (1) := To_U32 (StartAP'Address);
               ARMv7A.DMB;
               ARMv7A.SEV;
            end if;
         end;
      end if;
      -------------------------------------------------------------------------
      if True then
         declare
            Delay_Count : constant := 30_000_000;
            Value       : Unsigned_8;
         begin
            Value := 0;
            loop
               if (Value mod 10) = 0 then
                  Mutex.Acquire (M);
                  Console.Print ("hello, SweetAda", NL => True);
                  Mutex.Release (M);
               end if;
               Value := @ + 1;
               for Delay_Loop_Count in 1 .. Delay_Count loop CPU.NOP; end loop;
            end loop;
         end;
      end if;
      -------------------------------------------------------------------------
      loop null; end loop;
      -------------------------------------------------------------------------
   end Run;

end Application;
