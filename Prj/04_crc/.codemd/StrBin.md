```{.ada .bg-beige #lst-patterns lst-cap="StrBin"}
File : hex.adb

0036 |    function Value (Hex : String) return Interfaces.Unsigned_8 is
0037 |       use Interfaces;
0038 |       Vhigh, Vlow : Interfaces.Unsigned_8;
0039 |    begin
0040 |       Vhigh := Value (Hex (1));
0041 |       Vlow := Value (Hex (2));
0042 |       return Vhigh * 16 + Vlow;
0043 |    end Value;
```
