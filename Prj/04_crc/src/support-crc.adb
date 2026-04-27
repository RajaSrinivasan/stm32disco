with HAL; use HAL ;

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
   function Current_Value return Unsigned_32 is
   begin
      return Unsigned_32 (CRC_Periph.DR);
   end Current_Value;

   --  Feed one word directly to hardware DR
   procedure Feed_Word (Data : Unsigned_32) is
   begin
      CRC_Periph.DR := HAL.UInt32 (Data);
   end Feed_Word;

   --  Single word
   function Calculate (Data : in Unsigned_32)
      return Unsigned_32
   is
   begin
      Reset_Calculator;
      Feed_Word (Data);
      return Current_Value;
   end Calculate;

   --  Block of words
   function Calculate (Data : in Block_32)
      return Unsigned_32
   is
   begin
      Reset_Calculator;
      for Word of Data loop
         Feed_Word (Unsigned_32 (Word));
      end loop;
      return Current_Value;
   end Calculate;

   function Calculate ( Data : in Block_16 ) return Unsigned_32 is
      use System.Storage_Elements ;
   begin
      return Calculate ( Data'Address , 2 * Data'Length ) ;
   end Calculate ;

   function Calculate ( Data : in Block_8 ) return Unsigned_32 is
   begin
      return Calculate ( Data'Address , Data'Length ) ;
   end Calculate;

   function Calculate ( Data : in System.Storage_Elements.Storage_Array ) return Unsigned_32 is
   begin
      return Calculate ( Data'Address , Data'Length ) ;
   end Calculate ;   

   -- codemd: begin segment=blockcrc caption="CRC calculation of an arbitrary length memory block"
   function Calculate ( DataPtr : System.Address ; 
                        Length : System.Storage_Elements.Storage_Offset ) 
                        return Unsigned_32 is
      use System.Storage_Elements ;
      Data : Storage_Array (1..Length) ;
      for Data'Address use DataPtr ;

      use System.Storage_Elements ;
      longwords : System.Storage_Elements.Storage_Offset := Length / 4;      
      byte : System.Storage_Elements.Storage_Offset ;
      lastword : Unsigned_32 := 0;
      Shift_Count : Integer := 0;
   begin
      Reset_Calculator;
      for i in 1..longwords loop
         byte := (i-1)*4 + 1 ;
         Feed_Word ( Shift_Left(Unsigned_32(Data(byte+3)),24) + 
                     Shift_Left(Unsigned_32(Data(byte+2)),16) + 
                     Shift_Left(Unsigned_32(Data(byte+1)),8) + 
                     Unsigned_32(Data(byte)) ) ;
      end loop;
      if longwords * 4 < Data'Length then
         for i in  longwords*4 + 1 .. Data'Last loop
            if Shift_Count > 0 then
               lastword := Shift_Left( Unsigned_32(Data(i)) , 
                                       Shift_Count ) 
                                       + lastword ;
            else
               lastword := Unsigned_32(Data(i)) ;
            end if ;
            Shift_Count := Shift_Count + 8 ;      
         end loop;
         Feed_Word (lastword);
      end if ;

      return Current_Value;      
   end Calculate ;
   -- codemd: end
   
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