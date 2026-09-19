```{.ada .bg-beige #lst-patterns lst-cap="Attach and Initialize I2C3"}
File : toolkit-i2c.adb

0033 |    procedure Attach is
0034 |       cfg : stm32.i2c.I2C_Configuration ;
0035 |    begin
0036 |       pragma Debug(stm32.GPIO.Set(stm32.board.Blue_LED));
0037 |       Enable_Clock (GPIO_A);
0038 |       Enable_Clock (GPIO_C);
0039 |       Enable_Clock (I2C_3);
0040 |       Init_I2c3_GPIO ;
0041 |       cfg.Clock_Speed := 100_000 ; 
0042 |       cfg.Mode := stm32.i2c.I2C_Mode ;
0043 |       cfg.Addressing_Mode := stm32.i2c.Addressing_Mode_7bit ;
0044 |       cfg.Own_Address := 0;
0045 |       stm32.i2c.Configure (stm32.Device.i2c_3 , cfg );
0046 |       stm32.i2c.Set_State(stm32.Device.i2c_3 , true );
0047 |    end Attach ;
```
