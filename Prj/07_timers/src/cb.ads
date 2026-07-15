with Interfaces; use Interfaces;
with Ada.Synchronous_Task_Control;

package cb is
   -- codemd: begin segment=cbint caption="Callback Interface"
   LED_Toggle_Count : Integer := 0;
   procedure LED_Toggle_Callback (timerno : Integer);

   subtype DutyCycleRange is Integer range 75 .. 95;
   dutycycle : Integer := DutyCycleRange'first;

   procedure SetDutyCycle_Callback (timerno : Integer);

   TimeToReadSensors : Ada.Synchronous_Task_Control.Suspension_Object;
   procedure SensorsOnboard_Callback (timerno : Integer);

   -- codemd: end
end cb;
