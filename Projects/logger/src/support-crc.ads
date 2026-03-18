with Interfaces ;
package support.crc is
   pragma Elaborate_Body(support.crc) ;
   function Calculate ( Data : in Interfaces.Unsigned_32  ) return Interfaces.Unsigned_32 ;
end support.crc ;