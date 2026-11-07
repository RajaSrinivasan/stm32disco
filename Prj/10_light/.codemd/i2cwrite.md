```{.ada .bg-beige #lst-patterns lst-cap="Write to a register (memory) on the device device"}
File : toolkit-i2c.adb

0072 |    procedure Write
0073 |      (stat : out hal.i2c.I2C_Status;
0074 |       addr : hal.i2c.I2C_Address;
0075 |       reg  : hal.UInt16;
0076 |       data : in out hal.i2c.i2c_data) is
0077 |    begin
0078 |       stm32.i2c.Mem_Write
0079 |         (port,
0080 |          addr,
0081 |          Mem_Addr      => reg,
0082 |          Mem_Addr_Size => HAL.I2C.Memory_Size_8b,
0083 |          Data          => data,
0084 |          Status        => Stat);
0085 |    end Write;
```
