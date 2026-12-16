```{.ada .bg-beige #lst-patterns lst-cap="Bootloader: chip selects high before anything else"}
File : hw.adb

0104 |       --  PB12 is the microSD select, PD8 the BME280 select (PB11 in the
0105 |       --  standalone spiproj; here PB11 is USART3 RX for toolkit.datalogs
0106 |       --  and must not be driven).
0107 |       --  Latch the outputs high before switching the pins to output so the
0108 |       --  selects never glitch low.
0109 |       W32 (GPIOB + 16#18#, Shift_Left (Unsigned_32'(1), 12));
0110 |       W32 (GPIOD + 16#18#, Shift_Left (Unsigned_32'(1), 8));
0111 |       Pin_Out (GPIOB, 12);
0112 |       Pin_Out (GPIOD, 8);
```
