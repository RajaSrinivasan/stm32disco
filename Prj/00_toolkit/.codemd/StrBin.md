```{.ada .bg-beige #lst-patterns lst-cap="StrBin"}
File : hex.adb

0029 |    function Value (Arg : String) return Interfaces.Unsigned_8 is
0030 |       use Interfaces;
0031 |       Vhigh, Vlow : Interfaces.Unsigned_8;
0032 |    begin
0033 |       Vhigh := Value (Arg (1));
0034 |       Vlow := Value (Arg (2));
0035 |       return Vhigh * 16 + Vlow;
0036 |    end Value;
```
