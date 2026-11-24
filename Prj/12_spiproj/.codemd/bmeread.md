```{.ada .bg-beige #lst-patterns lst-cap="Read a BME280 register over SPI"}
File : bme280.adb

0091 |    function Read_Register (Addr : UInt8) return UInt8 is
0092 |       Ignored : UInt8;
0093 |       Value   : UInt8;
0094 |       pragma Unreferenced (Ignored);
0095 |    begin
0096 |       --  The BME280 treats the transaction as a read when bit 7 of the
0097 |       --  first byte is set (same convention as the library BMP280 driver).
0098 |       SPI_Bus.Select_BME;
0099 |       Ignored := Transfer (Addr or 16#80#);
0100 |       Value := Transfer (16#00#);
0101 |       SPI_Bus.Deselect_BME;
0102 |       return Value;
0103 |    end Read_Register;
```
