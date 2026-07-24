```{.ada .bg-beige #lst-patterns lst-cap="Eventflag interface"}
File : cb.adb

0055 |    procedure SensorsOnboard_Callback (timerno : Integer) is
0056 |    begin
0057 |       if timerno = 6 then
0058 |          stm32.Board.Toggle (stm32.Board.Red_LED);
0059 |          Ada.Synchronous_Task_Control.Set_True (TimeToReadSensors);
0060 |       end if;
0061 |    end SensorsOnboard_Callback;
```
