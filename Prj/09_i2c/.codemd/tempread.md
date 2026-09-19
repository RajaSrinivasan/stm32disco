```{.ada .bg-beige #lst-patterns lst-cap="Temperature sensor configuration"}
File : stts22h.adb

0044 |    function Read ( stat : out hal.i2c.I2C_Status ) return Temperature_Type is
0045 |       rawresult : hal.i2c.i2c_data( 1.. 2) ;
0046 |       result : Temperature_Type ;
0047 |    begin
0048 |       toolkit.i2c.Read( stat , Addr , REG_TEMP_L_OUT , rawresult );
0049 |       result := Temperature( Unsigned_8(rawresult(1)) , Unsigned_8(rawresult(2)) );
0050 |       return result ;
0051 |    end Read ;
```
