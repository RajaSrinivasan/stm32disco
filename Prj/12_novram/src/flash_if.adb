with System;
with System.Machine_Code; use System.Machine_Code;
with System.Storage_Elements; use System.Storage_Elements;

with HAL; use HAL;
with STM32_SVD.FLASH; use STM32_SVD.FLASH;

package body Flash_IF is
   pragma SPARK_Mode (Off);

   Code_End_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__code_flash_end";
   Novram_Start_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_start";
   Novram_Length_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_length";
   Novram_End_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_end";
   Bank_A_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_bank_a";
   Bank_B_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_bank_b";
   Bank_Size_Mark : Unsigned_8
     with Import, Convention => C, External_Name => "__novram_bank_size";

   function Addr_Of (Mark : Unsigned_8) return Unsigned_32 is
     (Unsigned_32 (System.Storage_Elements.To_Integer (Mark'Address)));

   function Code_Flash_End return Unsigned_32 is (Addr_Of (Code_End_Mark));
   function Novram_Start return Unsigned_32 is (Addr_Of (Novram_Start_Mark));
   function Novram_Length return Unsigned_32 is (Addr_Of (Novram_Length_Mark));
   function Novram_End return Unsigned_32 is (Addr_Of (Novram_End_Mark));
   function Bank_A_Start return Unsigned_32 is (Addr_Of (Bank_A_Mark));
   function Bank_B_Start return Unsigned_32 is (Addr_Of (Bank_B_Mark));
   function Bank_Size return Unsigned_32 is (Addr_Of (Bank_Size_Mark));

   KEY1 : constant HAL.UInt32 := 16#4567_0123#;
   KEY2 : constant HAL.UInt32 := 16#CDEF_89AB#;

   --  128 KiB sector erase max is well under 4 s at 168 MHz.
   Erase_Timeout_Cycles   : constant Unsigned_32 := 168_000_000 * 4;
   Program_Timeout_Cycles : constant Unsigned_32 := 168_000_000 / 10;
   Idle_Timeout_Cycles    : constant Unsigned_32 := 168_000_000 / 10;

   DEMCR     : Unsigned_32 with Volatile, Import,
     Address => System'To_Address (16#E000_EDFC#);
   DWT_CTRL  : Unsigned_32 with Volatile, Import,
     Address => System'To_Address (16#E000_1000#);
   DWT_CYCCNT : Unsigned_32 with Volatile, Import,
     Address => System'To_Address (16#E000_1004#);

   Saved_PRIMASK : Unsigned_32 := 0;
   Caches_Were_On : Boolean := False;
   Programming : Boolean := False;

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
      --  Reset is only allowed while the corresponding cache is disabled.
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

   function Sector_Index (Bank_Start : Unsigned_32) return Unsigned_32 is
   begin
      if Bank_Start = Bank_A_Start then
         return 10;
      elsif Bank_Start = Bank_B_Start then
         return 11;
      else
         return 16#FFFF_FFFF#;
      end if;
   end Sector_Index;

   function In_Novram (Address, Length : Unsigned_32) return Boolean is
      Limit : constant Unsigned_32 := Novram_End;
   begin
      return Length > 0
        and then Address >= Novram_Start
        and then Address < Limit
        and then Length <= Limit - Address;
   end In_Novram;

   function Byte_At (Address : Unsigned_32) return Unsigned_8 is
      V : Unsigned_8 with Volatile, Import, Address =>
        System'To_Address (System.Storage_Elements.Integer_Address (Address));
   begin
      return V;
   end Byte_At;

   function Halfword_At (Address : Unsigned_32) return Unsigned_16 is
      V : Unsigned_16 with Volatile, Import, Address =>
        System'To_Address (System.Storage_Elements.Integer_Address (Address));
   begin
      return V;
   end Halfword_At;

   function Word_At (Address : Unsigned_32) return Unsigned_32 is
      V : Unsigned_32 with Volatile, Import, Address =>
        System'To_Address (System.Storage_Elements.Integer_Address (Address));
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

   procedure Erase_Bank (Bank_Start : Unsigned_32; Outcome : out Status) is
      Index : constant Unsigned_32 := Sector_Index (Bank_Start);
      CR    : CR_Register;
   begin
      Outcome := OK;
      if Index > 11 or else not In_Novram (Bank_Start, Bank_Size) then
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
             PSIZE  => 2,  --  x32 at 3.3 V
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
   end Erase_Bank;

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
      if Address mod 4 /= 0 or else not In_Novram (Address, 4) then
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
      if Address mod 2 /= 0 or else not In_Novram (Address, 2) then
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
      if not In_Novram (Address, Unsigned_32 (Data'Length)) then
         Outcome := Rejected;
         return;
      end if;

      --  Align to a word with halfword / word stores.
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
            --  STM32F407 cannot program a single byte at 3.3 V safely in
            --  this driver; callers pad records to 4 bytes.
            Outcome := Rejected;
            return;
         end if;
      end loop;
   end Program;

   procedure Corrupt_Byte
     (Address : Unsigned_32;
      Outcome : out Status)
   is
      Current : Unsigned_8;
      Target  : Unsigned_8;
      Aligned : Unsigned_32;
      Half    : Unsigned_16;
   begin
      Outcome := OK;
      if not In_Novram (Address, 1) then
         Outcome := Rejected;
         return;
      end if;
      Current := Byte_At (Address);
      if Current = 0 then
         --  Already fully programmed; flip a neighbour if possible.
         Outcome := Failed;
         return;
      end if;
      --  Clear the lowest set bit so the stored CRC no longer matches.
      Target := Current and (Current - 1);

      Begin_Program (Outcome);
      if Outcome /= OK then
         return;
      end if;

      Aligned := Address and not 1;
      if Address = Aligned then
         Half := Unsigned_16 (Target)
           or Shift_Left (Unsigned_16 (Byte_At (Address + 1)), 8);
      else
         Half := Unsigned_16 (Byte_At (Aligned))
           or Shift_Left (Unsigned_16 (Target), 8);
      end if;
      Program_Halfword (Aligned, Half, Outcome);
      End_Program;
   end Corrupt_Byte;

end Flash_IF;
