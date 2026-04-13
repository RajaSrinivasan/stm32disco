```{.ada .bg-beige #lst-patterns lst-cap="Initialization of the external LED"}

File : status.adb

0004 |    procedure Initialize( dev : in out STM32.Board.User_LED) is
0005 |    begin
0006 |       Enable_Clock (dev) ;
0007 |       stm32.GPIO.Configure_IO
0008 |         (dev,
0009 |          (stm32.gpio.Mode_Out,
0010 |           Resistors   => stm32.gpio.Floating,
0011 |           Output_Type => stm32.gpio.Push_Pull,
0012 |           Speed       => stm32.gpio.Speed_100MHz));
0013 |       stm32.GPIO.Clear(dev) ;
0014 |    end Initialize;
```
