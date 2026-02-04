-- src/blinky_demo.adb
with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins

with support ;
procedure Blinker is
   use stm32.board ;
begin
   -- Initialize the board's hardware, including the pins connected to LEDs
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_On ;
   loop
      delay 1.0 ; 
      stm32.board.Turn_Off(Green_LED);
      delay 0.5 ;
      stm32.board.Turn_Off(Red_LED);
      delay 0.5 ;
      stm32.board.Turn_Off(Blue_LED);
      delay 0.5 ;
      stm32.board.Turn_On(Green_LED);
      stm32.board.Turn_On(Red_LED);
      stm32.board.Turn_On(Blue_LED);
   end loop;
end Blinker;
