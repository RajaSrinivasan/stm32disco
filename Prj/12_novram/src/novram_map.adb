with System;
with System.Storage_Elements; use System.Storage_Elements;
with toolkit.flash;

package body Novram_Map is
   pragma SPARK_Mode (Off);
   use type toolkit.flash.Status;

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

   function In_Novram (Address, Length : Unsigned_32) return Boolean is
      Limit : constant Unsigned_32 := Novram_End;
   begin
      return Length > 0
        and then Address >= Novram_Start
        and then Address < Limit
        and then Length <= Limit - Address;
   end In_Novram;

   procedure Erase_Bank (Bank_Start : Unsigned_32; Outcome : out Status) is
      Index : Unsigned_32;
   begin
      if Bank_Start = Bank_A_Start then
         Index := 10;
      elsif Bank_Start = Bank_B_Start then
         Index := 11;
      else
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      if not In_Novram (Bank_Start, Bank_Size)
        or else toolkit.flash.Sector_Start (Index) /= Bank_Start
      then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      toolkit.flash.Erase_Sector (Index, Outcome);
   end Erase_Bank;

   procedure Program
     (Address : Unsigned_32;
      Data    : System.Storage_Elements.Storage_Array;
      Outcome : out Status)
   is
   begin
      if Data'Length > 0
        and then not In_Novram (Address, Unsigned_32 (Data'Length))
      then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      toolkit.flash.Program (Address, Data, Outcome);
   end Program;

   procedure Corrupt_Byte (Address : Unsigned_32; Outcome : out Status) is
      Current : Unsigned_8;
      Target  : Unsigned_8;
      Aligned : Unsigned_32;
      Half    : Unsigned_16;
   begin
      Outcome := toolkit.flash.OK;
      if not In_Novram (Address, 1) then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      Current := toolkit.flash.Byte_At (Address);
      if Current = 0 then
         Outcome := toolkit.flash.Failed;
         return;
      end if;
      Target := Current and (Current - 1);

      toolkit.flash.Begin_Program (Outcome);
      if Outcome /= toolkit.flash.OK then
         return;
      end if;

      Aligned := Address and not 1;
      if Address = Aligned then
         Half := Unsigned_16 (Target)
           or Shift_Left
             (Unsigned_16 (toolkit.flash.Byte_At (Address + 1)), 8);
      else
         Half := Unsigned_16 (toolkit.flash.Byte_At (Aligned))
           or Shift_Left (Unsigned_16 (Target), 8);
      end if;
      toolkit.flash.Program_Halfword (Aligned, Half, Outcome);
      toolkit.flash.End_Program;
   end Corrupt_Byte;

end Novram_Map;
