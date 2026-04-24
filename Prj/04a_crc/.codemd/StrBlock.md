```{.ada .bg-beige #lst-patterns lst-cap="StrBlock"}
File : hex.adb

0040 |    function Value (Arg : String) return System.Storage_Elements.Storage_Array
0041 |    is
0042 |       use System.Storage_Elements;
0043 |       use Interfaces ;
0044 |       result : System.Storage_Elements.Storage_Array (1 .. Arg'Length / 2);
0045 |       h,l : Unsigned_8 ;
0046 |    begin
0047 |       for rptr in result'Range loop
0048 |          h := Value (Arg (Arg'First + 2 * Integer (rptr) - 1 - 1 ));
0049 |          l := Value (Arg (Arg'First +2 * Integer (rptr) - 1));
0050 |          result (rptr) := Storage_Element(h * 16 + l) ;
0051 |       end loop;
0052 |       return result;
0053 |    end Value;
```
