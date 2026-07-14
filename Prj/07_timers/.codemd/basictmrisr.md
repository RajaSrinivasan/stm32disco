```{.ada .bg-beige #lst-patterns lst-cap="Interrupt Service Routine"}
File : toolkit-timers.adb

0024 |       procedure ISR7 is
0025 |       begin
0026 |          -- Required to clear the interrupt state with minimal delay.
0027 |          -- The user callback can focus on its own functions
0028 |          STM32.Timers.Clear_Pending_Interrupt
0029 |            (STM32.Device.Timer_7, STM32.Timers.Timer_Update_Interrupt);
0030 |          -- invoke user callback. The callback should also be extremely fast 
0031 |          ucb_isr7.all (7);
0032 |       end ISR7;
```
