with STM32.Board; use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO; use STM32.GPIO;

package support.led is



   MAX_LEDS : constant Integer := 6 ;
   type spec_type is record
      id : Integer := 0 ;
      led     : GPIO_Point;
      offtime : duration;
      pattern : Character := ASCII.NUL ;
   end record;
   type spec_ptr_type is access spec_type;

   task type LED_Blinker (id : Integer);
   type led_blinker_ptr is access LED_Blinker;

   status_led : STM32.Board.User_LED renames STM32.Device.PC1 ;
   status_led_id : constant Integer := 1 ;
   status_led_blinker : LED_Blinker(status_led_id) ;
   support_led_spec : spec_ptr_type := new spec_type'(status_led_id , 
                                                      status_led ,
                                                      0.5 , 
                                                      'O' ) ;

   green_led_id : constant Integer := 2 ;
   red_led_id : constant Integer := 3 ;
   blue_led_id : constant Integer := 4 ;
   orange_led_id : constant Integer := 5 ;

   type spec_array_type is array (1 .. MAX_LEDS) of spec_ptr_type ;
   protected LED_Bank is
      entry Register ( spec : spec_ptr_type ) ;
      entry Set( id : in Integer ; pattern : in Character ) ;
      entry Get( id : in Integer ; spec : out spec_ptr_type ) ;
   private
      spec_array : spec_array_type ;
      next_id : Integer := 1 ;
   end LED_Bank;

   procedure Toggle( dev : in out STM32.Board.User_LED) ;

end support.led ;
