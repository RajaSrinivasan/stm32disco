with HAL; use HAL ;
with stm32_svd.crc ;
with stm32.rcc ;
with STM32_SVD.CRC; use STM32_SVD.CRC;

package body Support.CRC is

   procedure Reset_Calculator is
      Old : CR_Register := CRC_Periph.CR;
   begin
      Old.CR := True;
      CRC_Periph.CR := Old;
   end Reset_Calculator;

   --  Read current CRC value directly from hardware
   function Current_Value return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32 (CRC_Periph.DR);
   end Current_Value;

   --  Feed one word directly to hardware DR
   procedure Feed_Word (Data : Interfaces.Unsigned_32) is
   begin
      CRC_Periph.DR := HAL.UInt32 (Data);
   end Feed_Word;

   --  Single word
   function Calculate (Data : in Interfaces.Unsigned_32)
      return Interfaces.Unsigned_32
   is
   begin
      Reset_Calculator;
      Feed_Word (Data);
      return Current_Value;
   end Calculate;

   --  Block of words
   function Calculate (Data : in STM32.CRC.Block_32)
      return Interfaces.Unsigned_32
   is
   begin
      Reset_Calculator;
      for Word of Data loop
         Feed_Word (Interfaces.Unsigned_32 (Word));
      end loop;
      return Current_Value;
   end Calculate;

   --  Elaboration
begin
   STM32.RCC.CRC_Clock_Enable;
   declare
      Sync : HAL.UInt32 := CRC_Periph.DR with Volatile;
      pragma Unreferenced (Sync);
   begin
      null;
   end;
   Reset_Calculator;
end Support.CRC;