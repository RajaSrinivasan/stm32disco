with STM32.Board; use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO ; use STM32.GPIO ;
with support.rtclsi;


package support.led is
   pragma Elaborate_Body ;
   MAX_LEDS : constant Integer := 5 ;

   status_led : STM32.Board.User_LED renames STM32.Device.PC1 ;

   status_led_id : constant Integer := 1 ;
   green_led_id  : constant Integer := 2 ;
   blue_led_id   : constant Integer := 3 ;
   red_led_id    : constant Integer := 4 ;
   orange_led_id : constant Integer := 5 ;

   led_array : array (1 .. MAX_LEDS) of STM32.Board.User_LED := 
      ( status_led_id => status_led ,
        green_led_id  => STM32.Device.PC0 ,
        blue_led_id   => STM32.Device.PC2 ,
        red_led_id    => STM32.Device.PC3 ,
        orange_led_id => STM32.Device.PC4 ) ;

   type led_param is record
      pattern : Character := ASCII.NUL ;
      ON_Period : duration := 1.0 ;
   end record ;
   type led_param_array is array (1 .. MAX_LEDS) of led_param ;

   protected LED_Parameters is
      procedure Set_Pattern ( id : Integer ; pattern : Character ; ON_Period : duration ) ;
      procedure Clear_Pattern ( id : Integer ) ;
      procedure Get_Pattern ( id : Integer ; pattern : out Character ; ON_Period : out duration ) ;
   private
      params : led_param_array ;
   end LED_Parameters;

   type spec_type is record
      led     : STM32.GPIO.GPIO_Point;
      id : Integer ;
   end record;
   type spec_ptr_type is access spec_type;
   task type LED_Blinker (spec : spec_ptr_type);
   type led_blinker_ptr is access LED_Blinker;

end support.led ;
