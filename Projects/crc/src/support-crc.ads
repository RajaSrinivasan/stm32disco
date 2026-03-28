with HAL ;
with Interfaces ;
with System.Storage_Elements ;

package support.crc is
   pragma Elaborate_Body(support.crc) ;
   function Calculate ( Data : in Interfaces.Unsigned_32  ) return Interfaces.Unsigned_32 ;
   function Calculate ( Data : in System.Storage_Elements.Storage_Array ) return Interfaces.Unsigned_32 ;
   function Calculate ( Block_Ptr : System.Address ; Block_Len : Positive ) return Interfaces.Unsigned_32 ;
end support.crc ;