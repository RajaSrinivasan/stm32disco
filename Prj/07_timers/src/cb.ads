with Interfaces; use Interfaces;
with Ada.Synchronous_Task_Control ;
package cb is
   LED_Toggle_Count : Integer := 0 ;
   procedure LED_Toggle_Callback( timerno : Integer );
   TimeToReadSensors : Ada.Synchronous_Task_Control.Suspension_Object;
   procedure SensorsOnboard_Callback( timerno : Integer );
end cb ;