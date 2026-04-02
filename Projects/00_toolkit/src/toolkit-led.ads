with STM32.Board; use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO ; use STM32.GPIO ;

with toolkit.rtclsi;

package toolkit.led is
   pragma Elaborate_Body ;

   type spec_type is record
      led     : aliased STM32.GPIO.GPIO_Point;
      On_Time, Off_Time : Duration := 0.5;
   end record;   
   type spec_ptr_type is access spec_type;

   task type LED_Blinker (spec : spec_ptr_type);
   type led_blinker_ptr is access LED_Blinker;

   procedure Initialize( dev : in out STM32.Board.User_LED) ;

end toolkit.led ;
