with STM32.Board; use STM32.Board;
with STM32.Device; use STM32.Device;


package support.led is
   pragma Elaborate_Body ;
   MAX_LEDS : constant Integer := 6 ;

   status_led : STM32.Board.User_LED renames STM32.Device.PC1 ;

end support.led ;
