-----------------------------------------------------------------------------------------------------------------------
--                                                     SweetAda                                                      --
-----------------------------------------------------------------------------------------------------------------------
-- __HDS__                                                                                                           --
-- __FLN__ amiga.ads                                                                                                 --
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

pragma Style_Checks (Off);

with System;
with System.Storage_Elements;
with Interfaces;
with Interfaces.C;
with Definitions;
with Bits;
with Videofont8x8;

package Amiga
is

   --========================================================================--
   --                                                                        --
   --                                                                        --
   --                               Public part                              --
   --                                                                        --
   --                                                                        --
   --========================================================================--

   use System;
   use System.Storage_Elements;
   use Interfaces;
   use Interfaces.C;
   use Definitions;
   use Bits;

   ----------------------------------------------------------------------------
   -- AMIGA(R) Hardware Reference Manual
   -- COMMODORE-AMIGA, INC.
   -- THIRD EDITION
   ----------------------------------------------------------------------------

   -- chipset clock is 1/4 XTAL base frequency
   -- NTSC 28.63636 MHz --> CHIPSET_CLOCK = 28.63636 MHz / 4 = 7.15909 MHz
   -- PAL  28.37516 MHz --> CHIPSET_CLOCK = 28.37516 MHz / 4 = 7.09379 MHz
   CHIPSET_CLOCK_NTSC : constant := CLK_NTSCx2;
   CHIPSET_CLOCK_PAL  : constant := CLK_PALAmiga;

   -- Serial I/O Interface

   type SERDATR_Type is record
      DB      : Unsigned_8; -- Data bits
      STP_DB8 : Bits_1;     -- Stop bit if LONG, data bit if not
      STP     : Bits_1;     -- Stop bit
      Unused  : Bits_1;
      RXD     : Bits_1;     -- RXD pin receives UART serial data for direct bit test by the micro.
      TSRE    : Boolean;    -- Serial port transmit shift reg. empty
      TBE     : Boolean;    -- Serial port transmit buffer empty (mirror)
      RBF     : Boolean;    -- Serial port receive buffer full (mirror)
      OVRUN   : Boolean;    -- Serial port receiver overun
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 16;
   for SERDATR_Type use record
      DB      at 0 range  0 ..  7;
      STP_DB8 at 0 range  8 ..  8;
      STP     at 0 range  9 ..  9;
      Unused  at 0 range 10 .. 10;
      RXD     at 0 range 11 .. 11;
      TSRE    at 0 range 12 .. 12;
      TBE     at 0 range 13 .. 13;
      RBF     at 0 range 14 .. 14;
      OVRUN   at 0 range 15 .. 15;
   end record;

   type SERDAT_Type is record
      D : Unsigned_8; -- Data bits
      S : Bits_8;     -- Stop bit
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 16;
   for SERDAT_Type use record
      D at 0 range 0 ..  7;
      S at 0 range 8 .. 15;
   end record;

   type SERPER_Type is record
      RATE : Bits_15 := 0;     -- Defines baud rate=1/((N+1)*.2794 microseconds)
      LONG : Boolean := False; -- Defines serial receive as 9 bit word
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 16;
   for SERPER_Type use record
      RATE at 0 range  0 .. 14;
      LONG at 0 range 15 .. 15;
   end record;

   -- CUSTOM

   type CUSTOM_Type is record
      SERDATR : SERDATR_Type with Volatile => True, Full_Access_Only => True;
      INTENAR : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      INTREQR : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      SERDAT  : SERDAT_Type  with Volatile => True, Full_Access_Only => True;
      SERPER  : SERPER_Type  with Volatile => True, Full_Access_Only => True;
      COP1LCH : Unsigned_32  with Volatile => True, Full_Access_Only => True;
      COPJMP1 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      DIWSTRT : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      DIWSTOP : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      DDFSTRT : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      DDFSTOP : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      DMACON  : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      INTENA  : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      INTREQ  : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      BPLCON0 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      BPLCON1 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      BPL1MOD : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      BPL2MOD : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      COLOR00 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      COLOR01 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
      COLOR02 : Unsigned_16  with Volatile => True, Full_Access_Only => True;
   end record
      with Object_Size => 16#0186# * 8;
   for CUSTOM_Type use record
      SERDATR at 16#0018# range 0 .. 15;
      INTENAR at 16#001C# range 0 .. 15;
      INTREQR at 16#001E# range 0 .. 15;
      SERDAT  at 16#0030# range 0 .. 15;
      SERPER  at 16#0032# range 0 .. 15;
      COP1LCH at 16#0080# range 0 .. 31;
      COPJMP1 at 16#0088# range 0 .. 15;
      DIWSTRT at 16#008E# range 0 .. 15;
      DIWSTOP at 16#0090# range 0 .. 15;
      DDFSTRT at 16#0092# range 0 .. 15;
      DDFSTOP at 16#0094# range 0 .. 15;
      DMACON  at 16#0096# range 0 .. 15;
      INTENA  at 16#009A# range 0 .. 15;
      INTREQ  at 16#009C# range 0 .. 15;
      BPLCON0 at 16#0100# range 0 .. 15;
      BPLCON1 at 16#0102# range 0 .. 15;
      BPL1MOD at 16#0108# range 0 .. 15;
      BPL2MOD at 16#010A# range 0 .. 15;
      COLOR00 at 16#0180# range 0 .. 15;
      COLOR01 at 16#0182# range 0 .. 15;
      COLOR02 at 16#0184# range 0 .. 15;
   end record;

   CUSTOM_ADDRESS : constant := 16#00DF_F000#;

   CUSTOM : aliased CUSTOM_Type
      with Address    => System'To_Address (CUSTOM_ADDRESS),
           Volatile   => True,
           Import     => True,
           Convention => Ada;

   -- INTENA Interrupt Enable register
   TBE   : constant := 2#0000_0000_0000_0001#;
   SOFT  : constant := 2#0000_0000_0000_0100#;
   PORTS : constant := 2#0000_0000_0000_1000#;
   VERTB : constant := 2#0000_0000_0010_0000#;
   EXTER : constant := 2#0010_0000_0000_0000#;
   INTEN : constant := 2#0100_0000_0000_0000#;

   LACE        : constant := 2#0000_0000_0000_0100#;
   BPU0        : constant := 2#0001_0000_0000_0000#;
   BPU1        : constant := 2#0010_0000_0000_0000#;
   BPU2        : constant := 2#0100_0000_0000_0000#;
   HRES        : constant := 2#1000_0000_0000_0000#;
   NBITPLANES1 : constant := BPU0;
   -- offsets of bit-plane pointer registers to be used in setup Copper
   BPL1PTH     : constant := 16#E0#;
   BPL1PTL     : constant := 16#E2#;
   BPL2PTH     : constant := 16#E4#;
   BPL2PTL     : constant := 16#E6#;
   -- DMACON
   -- 15 SET/CLR 0=clear, 1=set bits that are set to 1 below
   -- 14 BBUSY   Blitter busy status bit (read only)
   -- 13 BZERO   Blitter logic zero status bit (read only)
   -- 12         Reserved/Unused
   -- 11         Reserved/Unused
   -- 10 BLTPRI  Blitter priority, 0=give every 4th cycle to CPU
   -- 09 DMAEN   Enable all DMA below
   -- 08 BPLEN   Bit plane (raster) DMA
   -- 07 COPEN   Copper DMA
   -- 06 BLTEN   Blitter DMA
   -- 05 SPREN   Sprite DMA
   -- 04 DSKEN   Disk DMA
   -- 03 AUD3EN  Audio channel 3 DMA
   -- 02 AUD2EN  Audio channel 2 DMA
   -- 01 AUD1EN  Audio channel 1 DMA
   -- 00 AUD0EN  Audio channel 0 DMA
   DMAF_COPPER : constant := 2#0000_0000_1000_0000#;
   DMAF_RASTER : constant := 2#0000_0001_0000_0000#;
   DMAF_MASTER : constant := 2#0000_0010_0000_0000#;
   DMACON_SET  : constant := 2#1000_0000_0000_0000#;

   procedure INTENA_ClearAll
      with Inline => True;

   procedure INTENA_ClearBitMask
      (Value : in Unsigned_16)
      with Inline => True;

   procedure INTENA_SetBitMask
      (Value : in Unsigned_16)
      with Inline => True;

   procedure INTREQ_ClearAll
      with Inline => True;

   procedure INTREQ_ClearBitMask
      (Value : in Unsigned_16)
      with Inline => True;

   procedure INTREQ_SetBitMask
      (Value : in Unsigned_16)
      with Inline => True;

   -- OCS video

   VIDEO_WIDTH  : constant := 640;
   VIDEO_HEIGHT : constant := 256;

   FRAMEBUFFER_BASEADDRESS : constant := 16#0003_0000#;

   Framebuffer : aliased Byte_Array (0 .. VIDEO_WIDTH * VIDEO_HEIGHT - 1)
      with Address    => System'To_Address (FRAMEBUFFER_BASEADDRESS),
           Volatile   => True,
           Import     => True,
           Convention => Ada;

   Copperlist : aliased U16_Array (0 .. 5)
      with Alignment               => 16#0000_1000#,
           Suppress_Initialization => True;

   subtype Video_X_Coordinate_Type is Natural
      range 0 .. VIDEO_WIDTH / Videofont8x8.Font_Width - 1;
   subtype Video_Y_Coordinate_Type is Natural
      range 0 .. VIDEO_HEIGHT / Videofont8x8.Font_Height - 1;

   type Cursor_Type is record
      X : Video_X_Coordinate_Type;
      Y : Video_Y_Coordinate_Type;
   end record;

   Cursor : Cursor_Type;

   procedure OCS_Clear_Screen;

   procedure OCS_Print
      (C : in Character);

   procedure OCS_Print
      (S : in String);

   procedure OCS_Setup;

   -- CIAs

   type CIA_PRA_Type is record
                     -- CIA A                           CIA B
      PA0 : Boolean; -- OVL   - Gary OVL                BUSY - Centronics busy (pin 11)
      PA1 : Boolean; -- LED   - Power LED output        POUT - Centronics paper out (pin 12)
      PA2 : Boolean; -- CHNG  - floppy disk change      SEL  - Centronics select (pin 13)
      PA3 : Boolean; -- WPROT - floppy disk write prot  DSR  - RS232 data set ready (pin 6)
      PA4 : Boolean; -- TRK0  - floppy disk TRK 0       CTS  - RS232 clear to send (pin 5)
      PA5 : Boolean; -- RDY   - floppy disk RDY         DCD  - RS232 carrier detect (pin 8)
      PA6 : Boolean; -- FIR0  - joystick 0 FIRE         RTS  - RS232 request to send (pin 4)
      PA7 : Boolean; -- FIR1  - joystick 1 FIRE         DTR  - RS232 data terminal ready (pin 20)
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 8;
   for CIA_PRA_Type use record
      PA0 at 0 range 0 .. 0;
      PA1 at 0 range 1 .. 1;
      PA2 at 0 range 2 .. 2;
      PA3 at 0 range 3 .. 3;
      PA4 at 0 range 4 .. 4;
      PA5 at 0 range 5 .. 5;
      PA6 at 0 range 6 .. 6;
      PA7 at 0 range 7 .. 7;
   end record;

   type CIA_PRB_Type is record
                     -- CIA A                   CIA B
      PB0 : Boolean; -- D0 - Centronics DATA0   STEP - move drive head by one track
      PB1 : Boolean; -- D1 - Centronics DATA1   DIR  - direction to move drive head: 1 = out to 0, 0 = in to track 79+
      PB2 : Boolean; -- D2 - Centronics DATA2   SIDE - select drive head: 1 = bottom, 0 = top
      PB3 : Boolean; -- D3 - Centronics DATA3   SEL0 - 0 = select DF0: 1 = not selected
      PB4 : Boolean; -- D4 - Centronics DATA4   SEL1 - 0 = select DF1:
      PB5 : Boolean; -- D5 - Centronics DATA5   SEL2 - 0 = select DF2:
      PB6 : Boolean; -- D6 - Centronics DATA6   SEL3 - 0 = select DF3:
      PB7 : Boolean; -- D7 - Centronics DATA7   MTR  - motor on/off status: 1 = off
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 8;
   for CIA_PRB_Type use record
      PB0 at 0 range 0 .. 0;
      PB1 at 0 range 1 .. 1;
      PB2 at 0 range 2 .. 2;
      PB3 at 0 range 3 .. 3;
      PB4 at 0 range 4 .. 4;
      PB5 at 0 range 5 .. 5;
      PB6 at 0 range 6 .. 6;
      PB7 at 0 range 7 .. 7;
   end record;

   type CIA_DDRA_Type is record
      DPA0 : Boolean;
      DPA1 : Boolean;
      DPA2 : Boolean;
      DPA3 : Boolean;
      DPA4 : Boolean;
      DPA5 : Boolean;
      DPA6 : Boolean;
      DPA7 : Boolean;
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 8;
   for CIA_DDRA_Type use record
      DPA0 at 0 range 0 .. 0;
      DPA1 at 0 range 1 .. 1;
      DPA2 at 0 range 2 .. 2;
      DPA3 at 0 range 3 .. 3;
      DPA4 at 0 range 4 .. 4;
      DPA5 at 0 range 5 .. 5;
      DPA6 at 0 range 6 .. 6;
      DPA7 at 0 range 7 .. 7;
   end record;

   type CIA_DDRB_Type is record
      DPB0 : Boolean;
      DPB1 : Boolean;
      DPB2 : Boolean;
      DPB3 : Boolean;
      DPB4 : Boolean;
      DPB5 : Boolean;
      DPB6 : Boolean;
      DPB7 : Boolean;
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 8;
   for CIA_DDRB_Type use record
      DPB0 at 0 range 0 .. 0;
      DPB1 at 0 range 1 .. 1;
      DPB2 at 0 range 2 .. 2;
      DPB3 at 0 range 3 .. 3;
      DPB4 at 0 range 4 .. 4;
      DPB5 at 0 range 5 .. 5;
      DPB6 at 0 range 6 .. 6;
      DPB7 at 0 range 7 .. 7;
   end record;

   OUTMODE_PULSE  : constant := 0; -- pulse
   OUTMODE_TOGGLE : constant := 1; -- toggle

   RUNMODE_RUN     : constant := 0; -- continuous mode
   RUNMODE_ONESHOT : constant := 1; -- one-shot mode

   INMODE_PULSE2 : constant := 0; -- Timer A counts 02 pulses
   INMODE_CNT    : constant := 1; -- Timer A counts positive CNT transitions

   SPMODE_IN  : constant := 0; -- Serial port=input  (external shift clock is required)
   SPMODE_OUT : constant := 1; -- Serial port=output (CNT is the source of the shift clock)

   type CIA_CRA_Type is record
      START   : Boolean;      -- start/stop Timer A
      PBON    : Boolean;      -- Timer A output on PB6
      OUTMODE : Bits_1;       -- OUTMODE
      RUNMODE : Bits_1;       -- RUNMODE
      LOAD    : Boolean;      -- force load
      INMODE  : Bits_1;       -- IMODE
      SPMODE  : Bits_1;       -- SPMODE
      Unused  : Bits_1  := 0;
   end record
      with Bit_Order   => Low_Order_First,
           Object_Size => 8;
   for CIA_CRA_Type use record
      START   at 0 range 0 .. 0;
      PBON    at 0 range 1 .. 1;
      OUTMODE at 0 range 2 .. 2;
      RUNMODE at 0 range 3 .. 3;
      LOAD    at 0 range 4 .. 4;
      INMODE  at 0 range 5 .. 5;
      SPMODE  at 0 range 6 .. 6;
      Unused  at 0 range 7 .. 7;
   end record;

   type CIA_Type is record
      PRA      : CIA_PRA_Type  with Volatile => True, Full_Access_Only => True;
      PRB      : CIA_PRB_Type  with Volatile => True, Full_Access_Only => True;
      DDRA     : CIA_DDRA_Type with Volatile => True, Full_Access_Only => True;
      DDRB     : CIA_DDRA_Type with Volatile => True, Full_Access_Only => True;
      TALO     : Unsigned_8    with Volatile => True, Full_Access_Only => True;
      TAHI     : Unsigned_8    with Volatile => True, Full_Access_Only => True;
      TBLO     : Unsigned_8    with Volatile => True, Full_Access_Only => True;
      TBHI     : Unsigned_8    with Volatile => True, Full_Access_Only => True;
      TOD10THS : Unsigned_8    with Volatile => True, Full_Access_Only => True; -- TOD Counter Low Byte
      TODSEC   : Unsigned_8    with Volatile => True, Full_Access_Only => True; -- TOD Counter Mid Byte
      TODMIN   : Unsigned_8    with Volatile => True, Full_Access_Only => True; -- TOD Counter High Byte
      TODHR    : Unsigned_8    with Volatile => True, Full_Access_Only => True; -- not connected
      SDR      : Unsigned_8    with Volatile => True, Full_Access_Only => True; -- Serial Data Register
      ICR      : Unsigned_8    with Volatile => True, Full_Access_Only => True;
      CRA      : CIA_CRA_Type  with Volatile => True, Full_Access_Only => True;
      CRB      : Unsigned_8    with Volatile => True, Full_Access_Only => True;
   end record
      with Object_Size => 16#0F01# * 8;
   for CIA_Type use record
      PRA      at 16#0000# range 0 .. 7;
      PRB      at 16#0100# range 0 .. 7;
      DDRA     at 16#0200# range 0 .. 7;
      DDRB     at 16#0300# range 0 .. 7;
      TALO     at 16#0400# range 0 .. 7;
      TAHI     at 16#0500# range 0 .. 7;
      TBLO     at 16#0600# range 0 .. 7;
      TBHI     at 16#0700# range 0 .. 7;
      TOD10THS at 16#0800# range 0 .. 7;
      TODSEC   at 16#0900# range 0 .. 7;
      TODMIN   at 16#0A00# range 0 .. 7;
      TODHR    at 16#0B00# range 0 .. 7;
      SDR      at 16#0C00# range 0 .. 7;
      ICR      at 16#0D00# range 0 .. 7;
      CRA      at 16#0E00# range 0 .. 7;
      CRB      at 16#0F00# range 0 .. 7;
   end record;

   -- MOS8520 CIA A U300, wired on D0..D7

   CIAA_ADDRESS : constant := 16#00BF_E001#;

   CIAA : aliased CIA_Type
      with Address    => System'To_Address (CIAA_ADDRESS),
           Volatile   => True,
           Import     => True,
           Convention => Ada;

   -- MOS8520 CIA B U301, wired on D8..D15

   CIAB_ADDRESS : constant := 16#00BF_D000#;

   CIAB : aliased CIA_Type
      with Address    => System'To_Address (CIAB_ADDRESS),
           Volatile   => True,
           Import     => True,
           Convention => Ada;

   procedure CIAA_ICR_ClearAll
      with Inline => True;

   procedure CIAA_ICR_ClearBitMask
      (Value : in Unsigned_8)
      with Inline => True;

   procedure CIAA_ICR_SetBitMask
      (Value : in Unsigned_8)
      with Inline => True;

pragma Warnings (Off);
   -- LVOs
   ExecBase         : constant Integer_Address := 4;
   -- exec.library
   LVOSupervisor    : constant Integer_Address := -30;
   LVOSuperState    : constant Integer_Address := -150;
   LVOCloseLibrary  : constant Integer_Address := -414;
   LVOOpenLibrary   : constant Integer_Address := -552;
   -- expansion.library
   ExpansionLibrary : aliased constant char_array := "expansion.library" & nul;
   LVOFindConfigDev : constant Integer_Address := -72;
pragma Warnings (On);

   -- ConfigDev types

   type Node_Type;
   type Node_Ptr is access all Node_Type;

   type Node_Type is record
      ln_Succ : Node_Ptr;   -- Pointer to next (successor)
      ln_Pred : Node_Ptr;   -- Pointer to previous (predecessor)
      ln_Type : Unsigned_8; -- Type
      ln_Pri  : Unsigned_8; -- Priority, for sorting
      ln_Name : Address;    -- ID string, null terminated
   end record
      with Alignment => 2;
   for Node_Type use record
      ln_Succ at 16#0# range 0 .. 31;
      ln_Pred at 16#4# range 0 .. 31;
      ln_Type at 16#8# range 0 ..  7;
      ln_Pri  at 16#9# range 0 ..  7;
      ln_Name at 16#A# range 0 .. 31;
   end record;

   -- first 16 bytes of the expansion ROM
   type ExpansionRom_Type is record
      er_Type         : Unsigned_8;  -- Board type, size and flags
      er_Product      : Unsigned_8;  -- Product number, assigned by manufacturer
      er_Flags        : Unsigned_8;  -- Flags
      er_Reserved03   : Unsigned_8;  -- Must be zero ($ff inverted)
      er_Manufacturer : Unsigned_16; -- Unique ID,ASSIGNED BY AmigaOS development team
      er_SerialNumber : Unsigned_32; -- Available for use by manufacturer
      er_InitDiagVec  : Unsigned_16; -- Offset to optional DiagArea structure
      er_Reserved0c   : Unsigned_8;
      er_Reserved0d   : Unsigned_8;
      er_Reserved0e   : Unsigned_8;
      er_Reserved0f   : Unsigned_8;
   end record
      with Object_Size => 16 * 8;
   for ExpansionRom_Type use record
      er_Type         at 16#0# range 0 ..  7;
      er_Product      at 16#1# range 0 ..  7;
      er_Flags        at 16#2# range 0 ..  7;
      er_Reserved03   at 16#3# range 0 ..  7;
      er_Manufacturer at 16#4# range 0 .. 15;
      er_SerialNumber at 16#6# range 0 .. 31;
      er_InitDiagVec  at 16#A# range 0 .. 15;
      er_Reserved0c   at 16#C# range 0 ..  7;
      er_Reserved0d   at 16#D# range 0 ..  7;
      er_Reserved0e   at 16#E# range 0 ..  7;
      er_Reserved0f   at 16#F# range 0 ..  7;
   end record;

   type ConfigDev_Type;
   type ConfigDev_Ptr is access all ConfigDev_Type;

   type DriverData_Type is array (0 .. 3) of Unsigned_32;

   type ConfigDev_Type is record
      cd_Node      : Node_Type;         -- List Node Structure
      cd_Flags     : Unsigned_8;        -- (read/write)
      cd_Pad       : Unsigned_8;        -- reserved
      cd_Rom       : ExpansionRom_Type; -- copy of board's expansion ROM
      cd_BoardAddr : Integer_Address;   -- where in memory the board was placed
      cd_BoardSize : Unsigned_32;       -- size of board in bytes
      cd_SlotAddr  : Unsigned_16;       -- which slot number (PRIVATE)
      cd_SlotSize  : Unsigned_16;       -- number of slots (PRIVATE)
      cd_Driver    : Integer_Address;   -- pointer to node of driver
      cd_NextCD    : ConfigDev_Ptr;     -- linked list of drivers to config
      cd_Unused    : DriverData_Type;   -- for whatever the driver wants
   end record
      with Object_Size => 68 * 8;
   for ConfigDev_Type use record
      cd_Node      at 16#00# range 0 .. (16#0E# * 8) - 1;
      cd_Flags     at 16#0E# range 0 ..  7;
      cd_Pad       at 16#0F# range 0 ..  7;
      cd_Rom       at 16#10# range 0 .. (16#10# * 8) - 1;
      cd_BoardAddr at 16#20# range 0 .. 31;
      cd_BoardSize at 16#24# range 0 .. 31;
      cd_SlotAddr  at 16#28# range 0 .. 15;
      cd_SlotSize  at 16#2A# range 0 .. 15;
      cd_Driver    at 16#2C# range 0 .. 31;
      cd_NextCD    at 16#30# range 0 .. 31;
      cd_Unused    at 16#34# range 0 .. (4 * 32) - 1;
   end record;

   -- Subprograms

   procedure Tclk_Init;

   procedure Serialport_RX
      (C : out Character);

   procedure Serialport_TX
      (C : in Character);

   procedure Serialport_Init;

   function OpenLibrary
      (Library_Name : char_array)
      return Integer_Address;

   procedure CloseLibrary
      (Library_Address : in Integer_Address);

   function FindConfigDev
      (Library_Base    : Integer_Address;
       oldDev          : Integer_Address;
       Manufacturer_ID : Unsigned_32;
       Product_ID      : Unsigned_32)
      return Integer_Address;

end Amiga;
