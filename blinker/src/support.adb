with STM32.Board;  -- HAL for board-specific features (like LEDs)
with STM32.GPIO;   -- HAL for General-Purpose Input/Output pins

package body support is
   use STM32.board, stm32.gpio ;
   task body aux_timer is
   begin
      loop
        Turn_Off(Orange_LED) ;
        delay 2.0 ;
        Turn_On(Orange_LED) ;
        delay 2.0 ;
      end loop ;
   end aux_timer ;
end support ;