with HAL ;
with Interfaces ;
with System.Storage_Elements ;
with STM32.crc ; 
package support.crc is
   pragma Elaborate_Body(support.crc) ;
 
   function Calculate ( Data : in Interfaces.Unsigned_32  ) return Interfaces.Unsigned_32 ;
   function Calculate ( Data : in STM32.crc.Block_32 ) return Interfaces.Unsigned_32 ;

end support.crc ;