```{.ada .bg-beige #lst-patterns lst-cap="Read a register (memory) from device"}
File : toolkit-i2c.adb

0051 |    procedure Read ( stat : out hal.i2c.I2C_Status ;
0052 |                     addr : hal.i2c.I2C_Address ; 
0053 |                     reg : hal.UInt16 ;
0054 |                     result : in out hal.i2c.i2c_data ) is
0055 |       Status : hal.i2c.i2c_status ;
0056 |    begin
0057 |       stm32.i2c.Mem_Read
0058 |          (This => port ,
0059 |           Addr => addr ,
0060 |           Mem_Addr => Reg ,
0061 |           Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
0062 |           Data => result ,
0063 |           Status => status );
0064 |       stat := Status ;
0065 |    end Read ;
```
