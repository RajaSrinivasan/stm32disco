with hal.GPIO ; use hal.GPIO ;
with toolkit.button ; use toolkit.button ;
with toolkit.led.health ; use toolkit.led.health ;
pragma Elaborate(toolkit.led.health) ;
with stm32.board ; use stm32.board ;
with stm32.gpio ; use stm32.gpio ;

procedure Button is
begin
   loop
      if stm32.gpio.Set(stm32.Board.User_Button_Point) then
         stm32.gpio.Set( stm32.board.Red_LED ) ;
      else
         stm32.gpio.Clear( stm32.board.Red_LED ) ;
      end if ;
      delay 0.1 ;
   end loop ;
end Button;
