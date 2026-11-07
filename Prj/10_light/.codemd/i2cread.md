```{.ada .bg-beige #lst-patterns lst-cap="Read a register (memory) from device"}
File : toolkit-i2c.adb

0052 |    procedure Read
0053 |      (stat   : out hal.i2c.I2C_Status;
0054 |       addr   : hal.i2c.I2C_Address;
0055 |       reg    : hal.UInt16;
0056 |       result : in out hal.i2c.i2c_data)
0057 |    is
0058 |       Status : hal.i2c.i2c_status;
0059 |    begin
0060 |       stm32.i2c.Mem_Read
0061 |         (This          => port,
0062 |          Addr          => addr,
0063 |          Mem_Addr      => Reg,
0064 |          Mem_Addr_Size => HAL.I2C.Memory_Size_8b,
0065 |          Data          => result,
0066 |          Status        => status);
0067 |       stat := Status;
0068 |    end Read;
```
