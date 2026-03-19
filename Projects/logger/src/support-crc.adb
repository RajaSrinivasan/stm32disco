with HAL ; use HAL ;
with STM32.RCC ;

with STM32.CRC ;
with System.Storage_Elements ; use System.Storage_Elements;

package body support.crc is
   
   function Calculate ( Data : in Interfaces.Unsigned_32  ) return Interfaces.Unsigned_32 is
      Crc : STM32.CRC.CRC_32 ;
      Result : UInt32 ;
   begin
      STM32.CRC.Reset_Calculator(crc) ;
      STM32.CRC.Update_CRC( Crc, HAL.UInt32( Data ), Result ) ;
      return Interfaces.Unsigned_32(STM32.CRC.Value( Crc )) ;
   end Calculate ;
   function Calculate ( Data : in System.Storage_Elements.Storage_Array ) return Interfaces.Unsigned_32 is
      Crc : STM32.CRC.CRC_32 ;
      Result : UInt32 ;
   begin
      STM32.CRC.Reset_Calculator(crc) ;
      return Interfaces.Unsigned_32(STM32.CRC.Value( Crc )) ;
   end Calculate ;

     function Calculate ( Block_Ptr : System.Address ; Block_Len : Positive ) return Interfaces.Unsigned_32 is
      Crc : STM32.CRC.CRC_32 ;
      Result : UInt32 := 0 ;
      Word_Count : Integer := Block_Len / 4 ;
   begin
      STM32.CRC.Reset_Calculator(crc) ;
      if 4 * Word_Count = block_len then
         declare
            words : STM32.CRC.Block_32(1 .. Word_Count) ;
            for words'Address use Block_Ptr ;
         begin
            STM32.CRC.Update_CRC( crc , Words , Result ) ; 
         end ;
      else
         declare
            words : STM32.CRC.Block_32(1..Word_Count) ;
            for words'Address use Block_Ptr ;
            bytes : STM32.CRC.Block_8(1 .. Block_Len - 4*Word_Count) ;
            for bytes'Address use Block_Ptr + Storage_Offset(4*Word_Count) ;
         begin
            STM32.CRC.Update_CRC( crc , Words , Result ) ; 
            STM32.CRC.Update_CRC( crc , bytes , Result ) ;
         end ;
      end if ;
      return Interfaces.Unsigned_32(STM32.CRC.Value( Crc )) ;
   end Calculate ;
begin
   STM32.rcc.CRC_Clock_Enable ;
end support.crc;