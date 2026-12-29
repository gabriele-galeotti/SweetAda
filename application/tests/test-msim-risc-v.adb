
with System.Storage_Elements;
with Configure;
with Bits;
with MMIO;
with Console;
with Time;
with RISCV;
with MTIME;
with MSIM;
with BSP;

package body Application
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                           Package subprograms                          --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   ----------------------------------------------------------------------------
   -- Run
   ----------------------------------------------------------------------------
   procedure Run
   is
   begin
      -------------------------------------------------------------------------
      if True then
         declare
            Delay_Count : constant := 1_500_000;
            TM          : Time.TM_Time;
         begin
            Console.Print ("hello, SweetAda", NL => True);
            loop
               Console.Print (
                  Prefix => "dcycles: ",
                  Value  => Bits.Make_Word (MSIM.dcycle.cycles_H, MSIM.dcycle.cycles_L),
                  NL     => True
                  );
               Console.Print (
                  Prefix => "mtime:   ",
                  Value  => MTIME.mtime_Read,
                  NL     => True
                  );
               Time.Make_Time (MSIM.dtime.seconds, TM);
               Console.Print (Prefix => "",  Value => Natural (TM.Year) + 1_900);
               Console.Print (Prefix => "-", Value => Natural (TM.Mon) + 1);
               Console.Print (Prefix => "-", Value => Natural (TM.MDay));
               Console.Print (Prefix => " ", Value => Natural (TM.Hour));
               Console.Print (Prefix => ":", Value => Natural (TM.Min));
               Console.Print (Prefix => ":", Value => Natural (TM.Sec));
               Console.Print (Prefix => " ", Value => MSIM.dtime.useconds);
               Console.Print_NewLine;
               for Delay_Loop_Count in 1 .. Delay_Count loop RISCV.NOP; end loop;
            end loop;
         end;
      end if;
      -------------------------------------------------------------------------
      loop null; end loop;
      -------------------------------------------------------------------------
   end Run;

end Application;
