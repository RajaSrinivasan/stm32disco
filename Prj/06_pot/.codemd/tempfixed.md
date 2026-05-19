```{.ada .bg-beige #lst-patterns lst-cap="Match the measurement accuracy"}
File : toolkit-adc.ads

0016 |    type Temperature_Type is delta 0.1 digits 3;
0017 |    function Raw_To_Celsius (Raw : Unsigned_16) return Temperature_Type;
```
