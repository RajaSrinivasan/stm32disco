```{.ada .bg-beige #lst-patterns lst-cap="Temperature Compute from raw values"}
File : stts22h.adb

0020 |    function Temperature( L,H : Unsigned_8 ) return Temperature_Type is
0021 |       valfull: aliased Unsigned_16 := Shift_Left(Unsigned_16(H),8) + Unsigned_16(L) ;
0022 |       valint : Short_Integer ;
0023 |       for valint'Address use valfull'Address ;
0024 |    begin
0025 |       return Temperature_Type( valint ) / Temp_Mult ;
0026 |    end Temperature;
```
