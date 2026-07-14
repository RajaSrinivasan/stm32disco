```{.ada .bg-beige #lst-patterns lst-cap="Initialization - basic timers"}
File : toolkit-timers.adb

0048 |       STM32.Device.Enable_Clock (tmr.all);
0049 |       case cadence is
0050 |          when One_Hz =>
0051 |             stm32.Timers.Configure
0052 |               (tmr.all, Prescaler => 8399, Period => 9999);
0053 | 
0054 |          when One_Fourth_Hz =>
0055 |             stm32.Timers.Configure
0056 |               (tmr.all, Prescaler => 41999, Period => 7999);
0057 |       end case;
0058 |       stm32.timers.Set_Autoreload_Preload (tmr.all, true);
0059 |       stm32.timers.Enable_Interrupt
0060 |         (tmr.all, stm32.timers.Timer_Update_Interrupt);
0061 |       stm32.timers.Enable (tmr.all);
```
