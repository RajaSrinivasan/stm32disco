-- src/blinker.adb
with Interfaces ; use Interfaces;

with HAL; use HAL;

with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins
with STM32.RNG.Interrupts;  use STM32.RNG.Interrupts;

with logs ;
procedure logger is
   use stm32.board;
   RI : UInt32 ;
begin
   Initialize_RNG;
   loop
      stm32.gpio.Toggle (Green_LED);
      RI := STM32.RNG.Interrupts.Random ;
      if (Unsigned_32(RI) and Unsigned_32(1))= 0
      then
         delay 1.0;
      else
         delay 2.0;
      end if ;
   end loop;
end logger ;
