with Interfaces ; use Interfaces;
with System.Storage_Elements ;
package support.crc is

   pragma Elaborate_Body(support.crc) ;
   
   -- codemd: begin segment=crcintfc caption="Interface to the CRC peripheral"
   function Calculate ( Data : in Unsigned_32  ) return Unsigned_32 ;
   function Calculate ( Data : in Block_32 ) return Unsigned_32 ;
   function Calculate ( Data : in Block_16 ) return Unsigned_32 ;
   function Calculate ( Data : in Block_8 ) return Unsigned_32 ;
   function Calculate ( Data : in System.Storage_Elements.Storage_Array )
                      return Unsigned_32 ;
   function Calculate ( DataPtr : System.Address ; 
                        Length : System.Storage_Elements.Storage_Offset )
                      return Unsigned_32 ;
   -- codemd: end

end support.crc ;