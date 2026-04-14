```{.ada .bg-beige #lst-patterns lst-cap="Primary function loop"}

File : blinker.adb

0018 |    STM32.Board.Initialize_LEDs;                    -- Onboard LEDs are initialized.
0019 |    stm32.board.All_LEDs_Off;                  
0020 |    loop
0021 |       -- Toogle the state of one LED and after a delay, toggle it again and then
0022 |       -- onto the next LED.
0023 |       stm32.gpio.Toggle (stm32.Board.Green_LED);
0024 |       delay 0.5;
0025 |       stm32.gpio.Toggle (stm32.Board.Green_LED);
0026 |       stm32.gpio.Toggle (stm32.Board.Blue_LED);
0027 |       delay 0.5;
0028 |       stm32.gpio.Toggle (stm32.Board.Blue_LED);
0029 |       stm32.gpio.Toggle (stm32.Board.Red_LED);
0030 |       delay 0.5;
0031 |       stm32.gpio.Toggle (stm32.Board.Red_LED);
0032 |       stm32.gpio.Toggle (stm32.Board.Orange_LED);
0033 |       delay 0.5;
0034 |       stm32.gpio.Toggle (stm32.Board.Orange_LED);
0035 |    end loop;
```
