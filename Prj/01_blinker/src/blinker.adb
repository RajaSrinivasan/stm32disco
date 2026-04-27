-- codemd: begin segment=env caption="Basic environment"
--   The packages referenced here are part of the Ada Driver Library. 
--   Only the STM32 relevant packages will be pulled in by the build system 
--   though the library itself is quite large and 
--   supports quite a few microcontroller families. 
with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;
-- codemd: end

-- Project: blinker
--   Classic "Hello World" of embedded programming: blink the LEDs on the board in a pattern.
--   In this example the LEDs light up in a counter clockwise pattern, with a delay of 0.5 seconds 
--   between each change.

procedure Blinker is
begin
   -- codemd: begin segment=mainloop caption="Primary function loop"
   STM32.Board.Initialize_LEDs;                    -- Onboard LEDs are initialized.
   stm32.board.All_LEDs_Off;                  
   loop
      -- Toogle the state of one LED and after a delay, toggle it again 
      --  and then onto the next LED.
      stm32.gpio.Toggle (stm32.Board.Green_LED);
      delay 0.5;
      stm32.gpio.Toggle (stm32.Board.Green_LED);
      stm32.gpio.Toggle (stm32.Board.Blue_LED);
      delay 0.5;
      stm32.gpio.Toggle (stm32.Board.Blue_LED);
      stm32.gpio.Toggle (stm32.Board.Red_LED);
      delay 0.5;
      stm32.gpio.Toggle (stm32.Board.Red_LED);
      stm32.gpio.Toggle (stm32.Board.Orange_LED);
      delay 0.5;
      stm32.gpio.Toggle (stm32.Board.Orange_LED);
   end loop;
   -- codemd: end
end Blinker;
