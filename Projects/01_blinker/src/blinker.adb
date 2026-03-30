with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;
procedure Blinker is
   External_LED : STM32.Board.User_LED renames STM32.Device.PC1 ;
begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;
   loop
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
end Blinker;
