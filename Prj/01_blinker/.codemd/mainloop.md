```{.ada .bg-beige #lst-patterns lst-cap="Primary function loop"}
File : blinker.adb

0019 |    STM32.Board.Initialize_LEDs;                    -- Onboard LEDs are initialized.
0020 |    stm32.board.All_LEDs_Off;                  
0021 |    loop
0022 |       -- Toogle the state of one LED and after a delay, toggle it again 
0023 |       --  and then onto the next LED.
0024 |       stm32.gpio.Toggle (stm32.Board.Green_LED);
0025 |       delay 0.5;
0026 |       stm32.gpio.Toggle (stm32.Board.Green_LED);
0027 |       stm32.gpio.Toggle (stm32.Board.Blue_LED);
0028 |       delay 0.5;
0029 |       stm32.gpio.Toggle (stm32.Board.Blue_LED);
0030 |       stm32.gpio.Toggle (stm32.Board.Red_LED);
0031 |       delay 0.5;
0032 |       stm32.gpio.Toggle (stm32.Board.Red_LED);
0033 |       stm32.gpio.Toggle (stm32.Board.Orange_LED);
0034 |       delay 0.5;
0035 |       stm32.gpio.Toggle (stm32.Board.Orange_LED);
0036 |    end loop;
```
