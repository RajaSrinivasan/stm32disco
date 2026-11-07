```{.ada .bg-beige #lst-patterns lst-cap="Read of raw values from tbe component"}
File : tsl2591x.adb

0080 |    procedure Read
0081 |    (This : in out TSL2591X_LightSensor;
0082 |       stat : out HAL.I2C.I2C_Status;
0083 |       CH0, CH1 : out Unsigned_16)
0084 |    is
0085 |       raw : HAL.I2C.I2C_Data (1 .. 4) := (others => 0);
0086 |    begin
0087 |       CH0 := 0; CH1 := 0;
0088 |       toolkit.i2c.Read (stat, This.adr, REG_CH0, raw);  -- REG_CH0 = 16#A0# or 16#14#
0089 |       if stat /= HAL.I2C.Ok then
0090 |          return;
0091 |       end if;
0092 |       CH0 := Unsigned_16 (raw (1)) + Unsigned_16 (raw (2)) * 16#100# ;
0093 |       CH1 := Unsigned_16 (raw (3)) + Unsigned_16 (raw (4)) * 16#100# ;
0094 |    end Read;
```
