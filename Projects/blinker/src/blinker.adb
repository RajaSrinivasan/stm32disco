with STM32.Board;  
with STM32.GPIO; 

procedure Blinker is
begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;
   loop
      stm32.gpio.Toggle (stm32.Board.Green_LED);
      delay 1.0;
   end loop;
end Blinker;
