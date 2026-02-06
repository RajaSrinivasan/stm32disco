
with STM32.GPIO;              use STM32.GPIO;
package support is

   -- Simple task to flash an LED every 1 second
   -- Purely to illustrate basic tasking
    task type aux_timer ;
    t1 : aux_timer ;

   type spec_type is
   record
      led : GPIO_Point ;
      offtime : duration ;
   end record ;
   type spec_ptr_type is access spec_type;
   task type LED_Blinker ( spec : spec_ptr_type) ;
   type led_blinker_ptr is access LED_Blinker ;


end support ;