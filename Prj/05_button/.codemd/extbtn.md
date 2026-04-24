```{.ada .bg-beige #lst-patterns lst-cap="External button application"}
File : button_ext.adb

0009 | procedure Button_ext is
0010 | begin
0011 |    stm32.gpio.Clear( stm32.board.Red_LED ) ;
0012 |    toolkit.button.Connect_Ext_Button ;
0013 |    loop
0014 |       if stm32.gpio.Set(toolkit.button.Ext_Button_Point) then
0015 |          stm32.gpio.Clear( stm32.board.Red_LED ) ;
0016 |       else
0017 |          stm32.gpio.Set( stm32.board.Red_LED ) ;
0018 |       end if ;
0019 |       delay 0.1 ;
0020 |    end loop ;
0021 | end Button_ext;
```
