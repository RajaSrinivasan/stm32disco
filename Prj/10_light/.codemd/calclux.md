```{.ada .bg-beige #lst-patterns lst-cap="Calculate the illuminance"}
File : tsl2591x.adb

0098 |    procedure Calculate_Lux
0099 |    (This : TSL2591X_LightSensor;
0100 |     CH0  : Unsigned_16;
0101 |     CH1  : Unsigned_16;
0102 |     value : out float ;
0103 |     irratio : out float ) is
0104 |     cpl : float := ( This.integtime * This.gain ) / Lux_Div ;
0105 |     ratio : float ;
0106 |    begin
0107 | 
0108 |       if CH0 = 0 or
0109 |          CH1 >= CH0
0110 |       then
0111 |          value := 0.0 ;
0112 |          irratio := 0.0 ;
0113 |          return ;
0114 |       end if ;
0115 | 
0116 |       Ratio := Float (CH1) / Float (CH0);
0117 |       irratio := ratio ;
0118 |       value :=
0119 |          ((Float (CH0 - CH1)) * (1.0 - Ratio))
0120 |          / cpl ;
0121 | 
0122 |    end Calculate_Lux;
```
