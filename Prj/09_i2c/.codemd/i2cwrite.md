```{.ada .bg-beige #lst-patterns lst-cap="Write to a register (memory) on the device device"}
File : toolkit-i2c.adb

0069 |    procedure Write ( stat : out hal.i2c.I2C_Status ;
0070 |                     addr : hal.i2c.I2C_Address ; 
0071 |                     reg : hal.UInt16 ;
0072 |                     data: in out hal.i2c.i2c_data ) is
0073 |    begin
0074 |      stm32.i2c.Mem_Write( port , addr , 
0075 |                   Mem_Addr => reg ,
0076 |                   Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
0077 |                   Data => data ,
0078 |                   Status => Stat );
0079 |    end Write ;
```
