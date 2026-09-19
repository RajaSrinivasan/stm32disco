```{.ada .bg-beige #lst-patterns lst-cap="Temperature sensor configuration"}
File : stts22h.adb

0067 |    procedure Setup ( stat : out hal.I2C.I2c_Status ) is
0068 |       CTRLVAL : constant :=   SETGET_CTRL_FREERUN +
0069 |                               SETGET_CTRL_IF_ADD_INC +
0070 |                               SETGET_CTRL_AVG0 +
0071 |                               SETGET_CTRL_AVG1 ;
0072 |       pkt : HAL.I2C.I2C_Data( 1 .. 1 );
0073 |    begin
0074 |       pkt(1) := CTRLVAL ;
0075 |       toolkit.i2c.Write( stat , addr , REG_CTRL , pkt );
0076 |    end Setup ;
```
