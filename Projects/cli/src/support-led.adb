
with STM32.GPIO ;

package body support.led is

   procedure Initialize( dev : in out STM32.Board.User_LED) is
   begin
      Enable_Clock (dev) ;
      stm32.GPIO.Configure_IO
        (dev,
         (stm32.gpio.Mode_Out,
          Resistors   => stm32.gpio.Floating,
          Output_Type => stm32.gpio.Push_Pull,
          Speed       => stm32.gpio.Speed_100MHz));

      stm32.GPIO.Clear(dev) ;
   end Initialize;

begin

   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;

   Initialize( status_led ) ;

end support.led ;