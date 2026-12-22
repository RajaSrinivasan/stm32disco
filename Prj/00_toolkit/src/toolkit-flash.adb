with System;
with System.Machine_Code; use System.Machine_Code;
with System.Storage_Elements; use System.Storage_Elements;

with HAL; use HAL;
with STM32_SVD.FLASH; use STM32_SVD.FLASH;

package body toolkit.flash is
   pragma SPARK_Mode (Off);

   KEY1 : constant HAL.UInt32 := 16#4567_0123#;
   KEY2 : constant HAL.UInt32 := 16#CDEF_89AB#;

   --  A 128 KiB sector erase stays under 4 s at 168 MHz.
   Erase_Timeout_Cycles   : constant Unsigned_32 := 168_000_000 * 4;
   Program_Timeout_Cycles : constant Unsigned_32 := 168_000_000 / 10;
   Idle_Timeout_Cycles    : constant Unsigned_32 := 168_000_000 / 10;

   DEMCR : Unsigned_32
     with Volatile, Import, Address => System'To_Address (16#E000_EDFC#);
   DWT_CTRL : Unsigned_32
     with Volatile, Import, Address => System'To_Address (16#E000_1000#);
   DWT_CYCCNT : Unsigned_32
     with Volatile, Import, Address => System'To_Address (16#E000_1004#);

   Saved_PRIMASK  : Unsigned_32 := 0;
   Caches_Were_On : Boolean := False;
   Programming    : Boolean := False;

   type Sector is record
      Start : Unsigned_32;
      Size  : Unsigned_32;
   end record;

   Sectors : constant array (0 .. 11) of Sector :=
     ((16#0800_0000#, 16 * 1024),
      (16#0800_4000#, 16 * 1024),
      (16#0800_8000#, 16 * 1024),
      (16#0800_C000#, 16 * 1024),
      (16#0801_0000#, 64 * 1024),
      (16#0802_0000#, 128 * 1024),
      (16#0804_0000#, 128 * 1024),
      (16#0806_0000#, 128 * 1024),
      (16#0808_0000#, 128 * 1024),
      (16#080A_0000#, 128 * 1024),
      (16#080C_0000#, 128 * 1024),
      (16#080E_0000#, 128 * 1024));

   procedure Enable_Cycle_Counter is
   begin
      DEMCR := DEMCR or 16#0100_0000#;
      DWT_CYCCNT := 0;
      DWT_CTRL := DWT_CTRL or 1;
   end Enable_Cycle_Counter;

   function Cycles return Unsigned_32 is (DWT_CYCCNT);

   procedure Disable_IRQ is
      Primask : Unsigned_32;
   begin
      Asm ("mrs %0, primask",
           Outputs  => Unsigned_32'Asm_Output ("=r", Primask),
           Volatile => True);
      Asm ("cpsid i", Volatile => True);
      Saved_PRIMASK := Primask;
   end Disable_IRQ;

   procedure Restore_IRQ is
   begin
      Asm ("msr primask, %0",
           Inputs   => Unsigned_32'Asm_Input ("r", Saved_PRIMASK),
           Volatile => True);
   end Restore_IRQ;

   procedure Disable_Caches is
      ACR : ACR_Register := FLASH_Periph.ACR;
   begin
      Caches_Were_On := ACR.ICEN or ACR.DCEN;
      ACR.ICEN := False;
      ACR.DCEN := False;
      FLASH_Periph.ACR := ACR;
   end Disable_Caches;

   procedure Restore_Caches is
      ACR : ACR_Register := FLASH_Periph.ACR;
   begin
      ACR.ICRST := True;
      ACR.DCRST := True;
      FLASH_Periph.ACR := ACR;
      ACR.ICRST := False;
      ACR.DCRST := False;
      FLASH_Periph.ACR := ACR;
      if Caches_Were_On then
         ACR.ICEN := True;
         ACR.DCEN := True;
         FLASH_Periph.ACR := ACR;
      end if;
   end Restore_Caches;

   procedure Clear_Status is
      SR : SR_Register := FLASH_Periph.SR;
   begin
      SR.EOP := True;
      SR.OPERR := True;
      SR.WRPERR := True;
      SR.PGAERR := True;
      SR.PGPERR := True;
      SR.PGSERR := True;
      FLASH_Periph.SR := SR;
   end Clear_Status;

   function Fault return Boolean is
      SR : constant SR_Register := FLASH_Periph.SR;
   begin
      return SR.OPERR or SR.WRPERR or SR.PGAERR or SR.PGPERR or SR.PGSERR;
   end Fault;

   function Wait_Idle (Limit : Unsigned_32) return Status is
      Start : constant Unsigned_32 := Cycles;
   begin
      loop
         if not FLASH_Periph.SR.BSY then
            if Fault then
               return Failed;
            end if;
            return OK;
         end if;
         if Cycles - Start >= Limit then
            return Status'(Timeout);
         end if;
      end loop;
   end Wait_Idle;

   function Unlock return Boolean is
   begin
      if not FLASH_Periph.CR.LOCK then
         return True;
      end if;
      FLASH_Periph.KEYR := KEY1;
      FLASH_Periph.KEYR := KEY2;
      return not FLASH_Periph.CR.LOCK;
   end Unlock;

   procedure Lock is
      CR : CR_Register := FLASH_Periph.CR;
   begin
      CR.LOCK := True;
      FLASH_Periph.CR := CR;
   end Lock;

   function In_Flash (Address, Length : Unsigned_32) return Boolean is
   begin
      return Length > 0
        and then Address >= Flash_Base
        and then Address < Flash_Limit
        and then Length <= Flash_Limit - Address;
   end In_Flash;

   function Sector_Start (Index : Unsigned_32) return Unsigned_32 is
   begin
      if Index > Last_Sector then
         return 0;
      end if;
      return Sectors (Integer (Index)).Start;
   end Sector_Start;

   function Sector_Size (Index : Unsigned_32) return Unsigned_32 is
   begin
      if Index > Last_Sector then
         return 0;
      end if;
      return Sectors (Integer (Index)).Size;
   end Sector_Size;

   function Byte_At (Address : Unsigned_32) return Unsigned_8 is
      V : Unsigned_8
        with Volatile, Import,
          Address => System'To_Address
            (System.Storage_Elements.Integer_Address (Address));
   begin
      return V;
   end Byte_At;

   function Halfword_At (Address : Unsigned_32) return Unsigned_16 is
      V : Unsigned_16
        with Volatile, Import,
          Address => System'To_Address
            (System.Storage_Elements.Integer_Address (Address));
   begin
      return V;
   end Halfword_At;

   function Word_At (Address : Unsigned_32) return Unsigned_32 is
      V : Unsigned_32
        with Volatile, Import,
          Address => System'To_Address
            (System.Storage_Elements.Integer_Address (Address));
   begin
      return V;
   end Word_At;

   procedure Read
     (Address : Unsigned_32;
      Data    : out System.Storage_Elements.Storage_Array)
   is
      Cursor : Unsigned_32 := Address;
   begin
      for I in Data'Range loop
         Data (I) := Storage_Element (Byte_At (Cursor));
         Cursor := Cursor + 1;
      end loop;
   end Read;

   procedure Store_Word (Address, Value : Unsigned_32) is
   begin
      Asm ("str %0, [%1]",
           Inputs   =>
             (Unsigned_32'Asm_Input ("r", Value),
              System.Address'Asm_Input
                ("r", System'To_Address
                   (System.Storage_Elements.Integer_Address (Address)))),
           Volatile => True);
   end Store_Word;

   procedure Store_Halfword (Address : Unsigned_32; Value : Unsigned_16) is
   begin
      Asm ("strh %0, [%1]",
           Inputs   =>
             (Unsigned_16'Asm_Input ("r", Value),
              System.Address'Asm_Input
                ("r", System'To_Address
                   (System.Storage_Elements.Integer_Address (Address)))),
           Volatile => True);
   end Store_Halfword;

   procedure Erase_Sector (Index : Unsigned_32; Outcome : out Status) is
      CR : CR_Register;
   begin
      Outcome := OK;
      if Index > Last_Sector then
         Outcome := Rejected;
         return;
      end if;

      Enable_Cycle_Counter;
      Disable_IRQ;
      Clear_Status;
      Outcome := Wait_Idle (Idle_Timeout_Cycles);
      if Outcome /= OK or else not Unlock then
         Lock;
         Restore_IRQ;
         if Outcome = OK then
            Outcome := Failed;
         end if;
         return;
      end if;

      Disable_Caches;
      Clear_Status;
      CR := (PG     => False,
             SER    => True,
             MER    => False,
             SNB    => CR_SNB_Field (Index),
             PSIZE  => 2,
             STRT   => True,
             EOPIE  => False,
             ERRIE  => False,
             LOCK   => False,
             others => <>);
      FLASH_Periph.CR := CR;
      Outcome := Wait_Idle (Erase_Timeout_Cycles);
      Restore_Caches;
      Lock;
      Restore_IRQ;
   end Erase_Sector;

   procedure Begin_Program (Outcome : out Status) is
   begin
      Enable_Cycle_Counter;
      Disable_IRQ;
      Clear_Status;
      Outcome := Wait_Idle (Idle_Timeout_Cycles);
      if Outcome /= OK or else not Unlock then
         Lock;
         Restore_IRQ;
         if Outcome = OK then
            Outcome := Failed;
         end if;
         return;
      end if;
      Disable_Caches;
      Programming := True;
      Outcome := OK;
   end Begin_Program;

   procedure End_Program is
   begin
      if Programming then
         Restore_Caches;
         Lock;
         Restore_IRQ;
         Programming := False;
      end if;
   end End_Program;

   procedure Program_Word
     (Address : Unsigned_32;
      Value   : Unsigned_32;
      Outcome : out Status)
   is
      CR : CR_Register;
   begin
      Outcome := OK;
      if Address mod 4 /= 0 or else not In_Flash (Address, 4) then
         Outcome := Rejected;
         return;
      end if;
      if not Programming then
         Outcome := Failed;
         return;
      end if;

      Clear_Status;
      CR := (PG     => True,
             SER    => False,
             MER    => False,
             SNB    => 0,
             PSIZE  => 2,
             STRT   => False,
             EOPIE  => False,
             ERRIE  => False,
             LOCK   => False,
             others => <>);
      FLASH_Periph.CR := CR;
      Store_Word (Address, Value);
      Outcome := Wait_Idle (Program_Timeout_Cycles);
      if Outcome = OK and then Word_At (Address) /= Value then
         Outcome := Failed;
      end if;
   end Program_Word;

   procedure Program_Halfword
     (Address : Unsigned_32;
      Value   : Unsigned_16;
      Outcome : out Status)
   is
      CR : CR_Register;
   begin
      Outcome := OK;
      if Address mod 2 /= 0 or else not In_Flash (Address, 2) then
         Outcome := Rejected;
         return;
      end if;
      if not Programming then
         Outcome := Failed;
         return;
      end if;

      Clear_Status;
      CR := (PG     => True,
             SER    => False,
             MER    => False,
             SNB    => 0,
             PSIZE  => 1,
             STRT   => False,
             EOPIE  => False,
             ERRIE  => False,
             LOCK   => False,
             others => <>);
      FLASH_Periph.CR := CR;
      Store_Halfword (Address, Value);
      Outcome := Wait_Idle (Program_Timeout_Cycles);
      if Outcome = OK and then Halfword_At (Address) /= Value then
         Outcome := Failed;
      end if;
   end Program_Halfword;

   procedure Program
     (Address : Unsigned_32;
      Data    : System.Storage_Elements.Storage_Array;
      Outcome : out Status)
   is
      Cursor : Storage_Offset := Data'First;
      Addr   : Unsigned_32 := Address;
      Word   : Unsigned_32;
      Half   : Unsigned_16;
   begin
      Outcome := OK;
      if Data'Length = 0 then
         return;
      end if;
      if not In_Flash (Address, Unsigned_32 (Data'Length)) then
         Outcome := Rejected;
         return;
      end if;

      while Cursor <= Data'Last loop
         if Addr mod 4 = 0 and then Cursor + 3 <= Data'Last then
            Word := Unsigned_32 (Data (Cursor))
              or Shift_Left (Unsigned_32 (Data (Cursor + 1)), 8)
              or Shift_Left (Unsigned_32 (Data (Cursor + 2)), 16)
              or Shift_Left (Unsigned_32 (Data (Cursor + 3)), 24);
            Program_Word (Addr, Word, Outcome);
            exit when Outcome /= OK;
            Cursor := Cursor + 4;
            Addr := Addr + 4;
         elsif Addr mod 2 = 0 and then Cursor + 1 <= Data'Last then
            Half := Unsigned_16 (Data (Cursor))
              or Shift_Left (Unsigned_16 (Data (Cursor + 1)), 8);
            Program_Halfword (Addr, Half, Outcome);
            exit when Outcome /= OK;
            Cursor := Cursor + 2;
            Addr := Addr + 2;
         else
            Outcome := Rejected;
            return;
         end if;
      end loop;
   end Program;

end toolkit.flash;
