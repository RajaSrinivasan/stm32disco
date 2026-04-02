with Interfaces ; use Interfaces;
with System ;
package toolkit.crc is

   pragma Elaborate_Body(toolkit.crc) ;
 
   function Calculate ( Data : in Unsigned_32  ) return Unsigned_32 ;
   function Calculate ( Data : Block_32_Ptr ) return Unsigned_32 ;
   function Calculate ( DataPtr : System.Address ; 
                        Length : Positive ) return Unsigned_32 ;

end toolkit.crc ;