```{.ada .bg-beige #lst-patterns lst-cap="Basic Timers"}
File : toolkit-timers.ads

0006 | 
0007 |    -- Following provide a very basic timer on the STM32F4 Discovery board
0008 |    -- Timerclock: 84 MHz
0009 |    -- 16 bit Prescaler and Reload Counters
0010 |    basic_1 : constant access stm32.timers.Timer := stm32.Device.Timer_6'access;
0011 |    basic_2 : constant access stm32.timers.Timer := stm32.Device.Timer_7'access;
0012 | 
0013 |    type UserCallback is access procedure (timerno : Integer);
0014 | 
0015 |    -- Some combination of Prescaler and the Counter can result in
0016 |    -- different cadences
0017 |    type cadence_type is (One_Hz, One_Fourth_Hz);
0018 | 
0019 |    procedure SetupBasic
0020 |      (tmr     : access stm32.timers.Timer;
0021 |       cb      : UserCallback;
0022 |       cadence : cadence_type := One_Hz);
0023 |       
```
