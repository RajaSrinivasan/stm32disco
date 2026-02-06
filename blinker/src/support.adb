
with STM32.Board;  -- HAL for board-specific features (like LEDs)


package body support is
   use STM32.board, stm32.gpio ;
   task body aux_timer is
   begin
      loop
        Turn_Off(Orange_LED) ;
        delay 1.0 ;
        Turn_On(Orange_LED) ;
        delay 1.0 ;
      end loop ;
   end aux_timer ;

   task body LED_Blinker is
      myled : GPIO_Point ;
      myofftime : duration ;
   begin
      myled := spec.led ;
      myofftime := spec.offtime ;

      loop
         stm32.gpio.Toggle(myled) ;
         delay myofftime ;
      end loop ;
    end LED_Blinker ;


   green : support.spec_ptr_type := new support.spec_type '( led => Green_LED , offtime =>1.0 );
   green_task : support.LED_Blinker ( green );

   red : support.spec_ptr_type := new support.spec_type '( led => Red_LED , offtime =>1.0 );
   red_task : support.LED_Blinker ( red );

   blue : support.spec_ptr_type := new support.spec_type '( led => Blue_LED , offtime =>1.0 );
   blue_task : support.LED_Blinker ( blue );

   Orange : support.spec_ptr_type := new support.spec_type '( led => Orange_LED , offtime =>1.0 );
   orange_task : support.LED_Blinker ( orange );

begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_On ;
end support ;