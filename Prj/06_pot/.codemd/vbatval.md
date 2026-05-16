```{.ada .bg-beige #lst-patterns lst-cap="Raw counts conversion - Voltages"}
File : toolkit-adc.adb

0074 |    function Raw_To_Volts (Raw : Unsigned_16) return Voltage_Type is
0075 |       V_Ref : constant Float := 3.3;
0076 |    begin
0077 |       return Voltage_Type ((Float (Raw) / 4095.0) * V_Ref);
0078 |    end Raw_To_Volts;
0079 | 
0080 |    function Raw_To_Volts_Vbat (Raw : Unsigned_16) 
0081 |                               return Voltage_Type is
0082 |       V_Ref        : constant Float := 3.3;
0083 |       VBat_Divisor : constant Float := 4.0; -- internal divider
0084 |    begin
0085 |       return Voltage_Type ((Float (Raw) / 4095.0) 
0086 |                            * V_Ref 
0087 |                            * VBat_Divisor);
0088 |    end Raw_To_Volts_VBat;
```
