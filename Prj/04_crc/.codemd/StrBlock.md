```{.ada .bg-beige #lst-patterns lst-cap="StrBlock"}
File : hex.adb

0057 |    function Value (Hex : String) return System.Storage_Elements.Storage_Array
0058 |    is
0059 |       use System.Storage_Elements;
0060 |       use Interfaces ;
0061 |       result : System.Storage_Elements.Storage_Array (1 .. Hex'Length / 2);
0062 |       h,l : Unsigned_8 ;
0063 |    begin
0064 |       pragma Debug(New_Line) ;
0065 |       pragma Debug(support.cli.Send( hex )); 
0066 |       pragma Debug(New_Line) ;
0067 |       for rptr in result'Range loop
0068 |          pragma Debug( support.cli.Send( rptr'Image )) ; 
0069 |          pragma Debug(New_Line);
0070 |          h := Value (Hex (Hex'First + 2 * Integer (rptr) - 1 - 1 ));
0071 |          l := Value (Hex (Hex'First +2 * Integer (rptr) - 1));
0072 |          result (rptr) := Storage_Element(h * 16 + l) ;
0073 |       end loop;
0074 |       return result;
0075 |    end Value;
```
