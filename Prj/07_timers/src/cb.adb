with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;
with STM32.Board;

with toolkit.led;
pragma Elaborate (toolkit.led);
pragma Unreferenced (toolkit.led);

with toolkit.logs;

package body cb is

   task TimeReporter;

   task body TimeReporter is
      myname     : toolkit.logs.Source_Name_Type := "......";
      oldcounter : Integer := 0;
   begin
      Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
   -- codemd: begin segment=ticker caption="Report ticker value"
      loop
         delay 1.0;
         if oldcounter /= LED_Toggle_Count then
            oldcounter := LED_Toggle_Count;
            toolkit.logs.logger.Put_Line
              ("Ticker " & oldcounter'Image, source => myname);
         end if;
      end loop;
   -- codemd: end
   end TimeReporter;
   procedure LED_Toggle_Callback (timerno : Integer) is
   begin
      if timerno = 7 then
         LED_Toggle_Count := LED_Toggle_Count + 1;
         stm32.Board.Toggle (stm32.Board.Green_LED);
      end if;
   end LED_Toggle_Callback;

   procedure SetDutyCycle_Callback( timerno : Integer ) is
   begin
      if timerno = 6 then
         if dutycycle < DutyCycleRange'Last
         then
            dutycycle := @ + 1;
         else
            dutycycle := DutyCycleRange'first ;
         end if ;   
      end if;
   end SetDutyCycle_Callback;

-- codemd: begin segment=event caption="Eventflag interface"
   procedure SensorsOnboard_Callback (timerno : Integer) is
   begin
      if timerno = 6 then
         stm32.Board.Toggle (stm32.Board.Red_LED);
         Ada.Synchronous_Task_Control.Set_True (TimeToReadSensors);
      end if;
   end SensorsOnboard_Callback;
-- codemd: end

end cb;
