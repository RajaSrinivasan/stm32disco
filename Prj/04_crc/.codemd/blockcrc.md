```{.ada .bg-beige #lst-patterns lst-cap="CRC calculation of an arbitrary length memory block"}
File : support-crc.adb

0066 |    function Calculate ( DataPtr : System.Address ; 
0067 |                         Length : System.Storage_Elements.Storage_Offset ) 
0068 |                         return Unsigned_32 is
0069 |       use System.Storage_Elements ;
0070 |       Data : Storage_Array (1..Length) ;
0071 |       for Data'Address use DataPtr ;
0072 | 
0073 |       use System.Storage_Elements ;
0074 |       longwords : System.Storage_Elements.Storage_Offset := Length / 4;      
0075 |       byte : System.Storage_Elements.Storage_Offset ;
0076 |       lastword : Unsigned_32 := 0;
0077 |       Shift_Count : Integer := 0;
0078 |    begin
0079 |       Reset_Calculator;
0080 |       for i in 1..longwords loop
0081 |          byte := (i-1)*4 + 1 ;
0082 |          Feed_Word ( Shift_Left(Unsigned_32(Data(byte+3)),24) + 
0083 |                      Shift_Left(Unsigned_32(Data(byte+2)),16) + 
0084 |                      Shift_Left(Unsigned_32(Data(byte+1)),8) + 
0085 |                      Unsigned_32(Data(byte)) ) ;
0086 |       end loop;
0087 |       if longwords * 4 < Data'Length then
0088 |          for i in  longwords*4 + 1 .. Data'Last loop
0089 |             if Shift_Count > 0 then
0090 |                lastword := Shift_Left( Unsigned_32(Data(i)) , 
0091 |                                        Shift_Count ) 
0092 |                                        + lastword ;
0093 |             else
0094 |                lastword := Unsigned_32(Data(i)) ;
0095 |             end if ;
0096 |             Shift_Count := Shift_Count + 8 ;      
0097 |          end loop;
0098 |          Feed_Word (lastword);
0099 |       end if ;
0100 | 
0101 |       return Current_Value;      
0102 |    end Calculate ;
```
