-- src/blinky_demo.adb
with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins

procedure Blinker is

begin

   -- Initialize the board's hardware, including the pins connected to LEDs
   STM32.Board.Initialize_LEDs;

   loop
      -- Toggle the state of all configured LEDs (On -> Off, Off -> On)
      --STM32.GPIO.Toggle (STM32.Board.All_LEDs);
      stm32.board.All_LEDs_On ;
      delay 1.0; -- Wait for 1500 milliseconds
      stm32.board.All_LEDs_Off ;
      delay 1.0;
   end loop;
end Blinker;
