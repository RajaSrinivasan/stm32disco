with STM32.Board ;

with toolkit.led ; 
pragma Elaborate( toolkit.led );
pragma Unreferenced( toolkit.led );

package body cb is
   procedure LED_Toggle_Callback( timerno : Integer ) is
   begin
      if timerno = 7
      then
         LED_Toggle_Count := LED_Toggle_Count + 1 ;
         stm32.Board.Toggle( stm32.Board.Green_LED );
      end if ;
   end LED_Toggle_Callback;

   procedure SensorsOnboard_Callback( timerno : Integer ) is
   begin
      if timerno = 6
      then
         stm32.Board.Toggle( stm32.Board.Red_LED );
         Ada.Synchronous_Task_Control.Set_True (TimeToReadSensors);
      end if ;
   end SensorsOnboard_Callback;

end cb ;