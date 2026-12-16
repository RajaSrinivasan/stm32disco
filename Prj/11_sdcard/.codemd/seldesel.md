```{.ada .bg-beige #lst-patterns lst-cap="Select and Deselect a device"}
File : toolkit-spi.adb

0085 |    procedure Select_Device (pt : in out GPIO_Point) is
0086 |    begin
0087 |       Clear(pt) ;
0088 |    end Select_Device;
0089 | 
0090 |    procedure Deselect_Device (pt : in out GPIO_Point) is
0091 |    begin
0092 |       Set(pt) ;
0093 |    end Deselect_Device;
```
