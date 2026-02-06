-- src/blinky_demo.adb

with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins

with support ;
pragma Elaborate( support );

procedure Blinker is

   use stm32.board ;
begin
    loop
      stm32.gpio.Toggle(Green_LED) ;
      delay 1.0 ;
   end loop ;
end Blinker;
