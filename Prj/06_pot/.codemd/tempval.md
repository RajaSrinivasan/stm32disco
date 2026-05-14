```{.ada .bg-beige #lst-patterns lst-cap="Raw counts Temperature - deg C"}
File : toolkit-adc.adb

0107 |    function Raw_To_Celsius (Raw : Unsigned_16) 
0108 |                            return Temperature_Type is
0109 |       V_Ref     : constant Float := 3.3;
0110 |       V_25      : constant Float := 0.760;   -- volts at 25 Â°C
0111 |       Avg_Slope : constant Float := 0.0025;  -- 2.5 mV/Â°C
0112 |       V_Sense   : Float;
0113 |    begin
0114 |       V_Sense := (Float (Raw) / 4095.0) * V_Ref;
0115 |       return Temperature_Type (((V_Sense - V_25) / Avg_Slope) 
0116 |                               + 25.0);
0117 |    end Raw_To_Celsius;
```
