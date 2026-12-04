```{.ada .bg-beige #lst-patterns lst-cap="One chip select at a time"}
File : spi_bus.adb

0084 |    procedure Select_SD is
0085 |    begin
0086 |       BME_CS.Set;
0087 |       SD_CS.Clear;
0088 |    end Select_SD;
0089 | 
0090 |    -----------------
0091 |    -- Deselect_SD --
0092 |    -----------------
0093 | 
0094 |    procedure Deselect_SD is
0095 |    begin
0096 |       SD_CS.Set;
0097 |    end Deselect_SD;
0098 | 
0099 |    ----------------
0100 |    -- Select_BME --
0101 |    ----------------
0102 | 
0103 |    procedure Select_BME is
0104 |    begin
0105 |       SD_CS.Set;
0106 |       BME_CS.Clear;
0107 |    end Select_BME;
0108 | 
0109 |    ------------------
0110 |    -- Deselect_BME --
0111 |    ------------------
0112 | 
0113 |    procedure Deselect_BME is
0114 |    begin
0115 |       BME_CS.Set;
0116 |    end Deselect_BME;
```
