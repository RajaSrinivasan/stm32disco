with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;
with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;

with cmd ;

with support.led; use support.led;
pragma Elaborate (support.led);

with terminal.serve ; use terminal.serve;
pragma Elaborate (terminal.serve);

procedure cli is
begin
   support.led.LED_Bank.Register( support.led.support_led_spec ) ;
   loop
      delay 60.0 ;
   end loop;   
end cli ;