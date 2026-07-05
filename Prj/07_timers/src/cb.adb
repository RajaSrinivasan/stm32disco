with STM32.Board ;

with toolkit.led ; 
pragma Elaborate( toolkit.led );
pragma Unreferenced( toolkit.led );
with toolkit.logs ;
pragma Elaborate( toolkit.logs );
package body cb is

   procedure LED_Toggle_Callback( timerno : Integer ) is
      ledtoggle_cb : constant toolkit.logs.Source_Name_Type := "ledtog";
   begin
      if timerno = 7
      then
         LED_Toggle_Count := LED_Toggle_Count + 1 ;
         stm32.Board.Toggle( stm32.Board.Green_LED );
      end if ;
   end LED_Toggle_Callback;
end cb ;