```{.ada .bg-beige #lst-patterns lst-cap="Select and Deselect a device"}
File : toolkit-spi.adb

0086 |    procedure Select_Device (pt : in out GPIO_Point) is
0087 |    begin
0088 |       Clear(pt) ;
0089 |    end Select_Device;
0090 | 
0091 |    procedure Deselect_Device (pt : in out GPIO_Point) is
0092 |    begin
0093 |       Set(pt) ;
0094 |    end Deselect_Device;
```
