```{.ada .bg-beige #lst-patterns lst-cap="Eventflag interface"}
File : cb.adb

0044 |    procedure SensorsOnboard_Callback (timerno : Integer) is
0045 |    begin
0046 |       if timerno = 6 then
0047 |          stm32.Board.Toggle (stm32.Board.Red_LED);
0048 |          Ada.Synchronous_Task_Control.Set_True (TimeToReadSensors);
0049 |       end if;
0050 |    end SensorsOnboard_Callback;
```
