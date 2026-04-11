package body status is
   use stm32.Device;
   -- codemd: begin segment=statimpl caption="Initialization of the external LED"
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
   -- codemd: end

   procedure Toggle( dev : in out STM32.Board.User_LED) is
   begin
      stm32.GPIO.Toggle(dev) ;
   end Toggle;

end status ;