-- src/blinky_demo.adb

with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins

with support ;
procedure Blinker is
   use stm32.board ;
begin
   -- Initialize the board's hardware, including the pins connected to LEDs
   null ;
end Blinker;
