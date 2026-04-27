```{.ada .bg-beige #lst-patterns lst-cap="Interface to the CRC peripheral"}
File : support-crc.ads

0008 |    function Calculate ( Data : in Unsigned_32  ) return Unsigned_32 ;
0009 |    function Calculate ( Data : in Block_32 ) return Unsigned_32 ;
0010 |    function Calculate ( Data : in Block_16 ) return Unsigned_32 ;
0011 |    function Calculate ( Data : in Block_8 ) return Unsigned_32 ;
0012 |    function Calculate ( Data : in System.Storage_Elements.Storage_Array )
0013 |                       return Unsigned_32 ;
0014 |    function Calculate ( DataPtr : System.Address ; 
0015 |                         Length : System.Storage_Elements.Storage_Offset )
0016 |                       return Unsigned_32 ;
```
