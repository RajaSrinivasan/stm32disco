-- src/blinker.adb
with Interfaces ; use Interfaces;


with HAL; use HAL;
with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins
with STM32.RNG.Interrupts;  use STM32.RNG.Interrupts;
with STM32.Device;  use STM32.Device;
with logs ;

with support.rtclsi ; use support.rtclsi ;

procedure logger is
   use stm32.board;
   RI : UInt32 ;
   seconds : Uint8 := 0 ;
begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;
   Initialize_RNG;
   Logs.Initialize ;
   Initialize ;
   Set_Date( 26 , 02 , 13 , 5 ) ;
   Set_Time (Hour => 23 , Minute => 55 , Second => 0);
   loop
      stm32.gpio.Toggle (Green_LED);
      RI := STM32.RNG.Interrupts.Random ;
      logs.Put_Line( USART_1 , 
                     RI'Image );
      seconds := seconds + 1 ;
      if seconds = 60
      then
         seconds := 0 ;
         logs.Put_Line( USART_1 , "Minute Mark");
      end if ;
      if (Unsigned_32(RI) and Unsigned_32(1))= 0
      then
         delay 1.0;
      else
         delay 2.0;
      end if ;
   end loop;
end logger ;
