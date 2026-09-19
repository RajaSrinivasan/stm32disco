with stm32.Board;
with STM32.GPIO;

package body toolkit.led is
   pragma SPARK_Mode (Off);

   procedure Initialize (dev : in out STM32.Board.User_LED) is
   begin
      Enable_Clock (dev);
      stm32.GPIO.Configure_IO
        (dev,
         (stm32.gpio.Mode_Out,
          Resistors   => stm32.gpio.Floating,
          Output_Type => stm32.gpio.Push_Pull,
          Speed       => stm32.gpio.Speed_100MHz));
      stm32.GPIO.Clear (dev);
   end Initialize;

   task body LED_Blinker is
   begin
      loop
         stm32.gpio.Set (spec.led);
         delay spec.On_Time;
         stm32.gpio.Clear (spec.led);
         delay spec.Off_Time;
      end loop;
   end LED_Blinker;
begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;
end toolkit.led;
