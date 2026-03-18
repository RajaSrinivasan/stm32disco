with HAL ; use HAL ;
with STM32.CRC ;
package body support.crc is
   
   function Calculate ( Data : in Interfaces.Unsigned_32  ) return Interfaces.Unsigned_32 is
      Crc : STM32.CRC.CRC_32 ;
      Result : UInt32 ;
   begin
      STM32.CRC.Reset_Calculator(crc) ;
      STM32.CRC.Update_CRC( Crc, HAL.UInt32( Data ), Result ) ;
      return Interfaces.Unsigned_32(STM32.CRC.Value( Crc )) ;
   end Calculate ;

end support.crc;