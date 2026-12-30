-----------------------------------------------------------------------------------------------------------------------
--                                                     SweetAda                                                      --
-----------------------------------------------------------------------------------------------------------------------
-- __HDS__                                                                                                           --
-- __FLN__ armv7a.adb                                                                                                --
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

pragma Restrictions (No_Elaboration_Code);

with System.Machine_Code;
with Definitions;

package body ARMv7A
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Local declarations                           --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   use System.Machine_Code;

   CRLF : String renames Definitions.CRLF;

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Package subprograms                          --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   ----------------------------------------------------------------------------
   -- MPIDR_Read
   ----------------------------------------------------------------------------
   function MPIDR_Read
      return MPIDR_Type
   is
      Value : MPIDR_Type;
   begin
      Asm (
           Template => ""                                 & CRLF &
                       "        mrc     p15,0,%0,c0,c0,5" & CRLF &
                       "",
           Outputs  => MPIDR_Type'Asm_Output ("=r", Value),
           Inputs   => No_Input_Operands,
           Clobber  => "",
           Volatile => True
          );
      return Value;
   end MPIDR_Read;

   ----------------------------------------------------------------------------
   -- NOP
   ----------------------------------------------------------------------------
   procedure NOP
   is
   begin
      Asm (
           Template => ""            & CRLF &
                       "        nop" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "",
           Volatile => True
          );
   end NOP;

   ----------------------------------------------------------------------------
   -- BREAKPOINT
   ----------------------------------------------------------------------------
   procedure BREAKPOINT
   is
   begin
      Asm (
           Template => ""             & CRLF &
                       "        bkpt" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "",
           Volatile => True
          );
   end BREAKPOINT;

   ----------------------------------------------------------------------------
   -- WFE
   ----------------------------------------------------------------------------
   procedure WFE
   is
   begin
      Asm (
           Template => ""            & CRLF &
                       "        wfe" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end WFE;

   ----------------------------------------------------------------------------
   -- WFI
   ----------------------------------------------------------------------------
   procedure WFI
   is
   begin
      Asm (
           Template => ""            & CRLF &
                       "        wfi" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end WFI;

   ----------------------------------------------------------------------------
   -- DMB
   ----------------------------------------------------------------------------
   procedure DMB
   is
   begin
      Asm (
           Template => ""            & CRLF &
                       "        dmb" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end DMB;

   ----------------------------------------------------------------------------
   -- DSB
   ----------------------------------------------------------------------------
   procedure DSB
   is
   begin
      Asm (
           Template => ""            & CRLF &
                       "        dsb" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end DSB;

   ----------------------------------------------------------------------------
   -- SEV
   ----------------------------------------------------------------------------
   procedure SEV
   is
   begin
      DSB;
      Asm (
           Template => ""            & CRLF &
                       "        sev" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "",
           Volatile => True
          );
   end SEV;

   ----------------------------------------------------------------------------
   -- Irq_Enable
   ----------------------------------------------------------------------------
   procedure Irq_Enable
   is
   begin
      Asm (
           Template => ""                  & CRLF &
                       "        cpsie   i" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end Irq_Enable;

   ----------------------------------------------------------------------------
   -- Irq_Disable
   ----------------------------------------------------------------------------
   procedure Irq_Disable
   is
   begin
      Asm (
           Template => ""                  & CRLF &
                       "        cpsid   i" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end Irq_Disable;

   ----------------------------------------------------------------------------
   -- Fiq_Enable
   ----------------------------------------------------------------------------
   procedure Fiq_Enable
   is
   begin
      Asm (
           Template => ""                  & CRLF &
                       "        cpsie   f" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end Fiq_Enable;

   ----------------------------------------------------------------------------
   -- Fiq_Disable
   ----------------------------------------------------------------------------
   procedure Fiq_Disable
   is
   begin
      Asm (
           Template => ""                  & CRLF &
                       "        cpsid   f" & CRLF &
                       "",
           Outputs  => No_Output_Operands,
           Inputs   => No_Input_Operands,
           Clobber  => "memory",
           Volatile => True
          );
   end Fiq_Disable;

end ARMv7A;
