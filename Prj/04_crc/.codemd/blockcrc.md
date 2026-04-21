```{.ada .bg-beige #lst-patterns lst-cap="CRC calculation of an arbitrary length memory block"}
File : support-crc.adb

0066 |    function Calculate ( DataPtr : System.Address ; Length : System.Storage_Elements.Storage_Offset ) return Unsigned_32 is
0067 |       use System.Storage_Elements ;
0068 |       Data : Storage_Array (1..Length) ;
0069 |       for Data'Address use DataPtr ;
0070 | 
0071 |       use System.Storage_Elements ;
0072 |       longwords : System.Storage_Elements.Storage_Offset := Length / 4;      
0073 |       byte : System.Storage_Elements.Storage_Offset ;
0074 |       lastword : Unsigned_32 := 0;
0075 |       Shift_Count : Integer := 0;
0076 |    begin
0077 |       Reset_Calculator;
0078 |       for i in 1..longwords loop
0079 |          byte := (i-1)*4 + 1 ;
0080 |          Feed_Word ( Shift_Left(Unsigned_32(Data(byte+3)),24) + 
0081 |                      Shift_Left(Unsigned_32(Data(byte+2)),16) + 
0082 |                      Shift_Left(Unsigned_32(Data(byte+1)),8) + 
0083 |                      Unsigned_32(Data(byte)) ) ;
0084 |       end loop;
0085 |       if longwords * 4 < Data'Length then
0086 |          for i in  longwords*4 + 1 .. Data'Last loop
0087 |             if Shift_Count > 0 then
0088 |                lastword := Shift_Left( Unsigned_32(Data(i)) , Shift_Count ) + lastword ;
0089 |             else
0090 |                lastword := Unsigned_32(Data(i)) ;
0091 |             end if ;
0092 |             Shift_Count := Shift_Count + 8 ;      
0093 |          end loop;
0094 |          Feed_Word (lastword);
0095 |       end if ;
0096 | 
0097 |       return Current_Value;      
0098 |    end Calculate ;
```
