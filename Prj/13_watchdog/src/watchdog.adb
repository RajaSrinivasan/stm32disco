------------------------------------------------------------------------------
--  13_watchdog: demo of toolkit.watchdog.
--
--  One task (Barker) barks at 10 Hz for 10 s and then stops. The watchdog
--  counts one missed bark per 100 ms and fires on the fifth, about 10.5 s
--  after reset: it logs the event and blinks the Orange LED at 4 Hz.
--
--  Text log: toolkit.logs on USART2 (PA2/PA3, 115200 8N1).
--  LEDs: green 1 Hz = toolkit health blinker (program alive).
--        orange 4 Hz = watchdog fired (latched until reset).
--
--  Enabling the watchdog takes nothing more than the "with" below.
------------------------------------------------------------------------------

with Ada.Real_Time; use Ada.Real_Time;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs;

-- codemd: begin segment=appwdenable caption="Enable the watchdog"
with toolkit.watchdog;
pragma Elaborate (toolkit.watchdog);

with Barker;
pragma Unreferenced (Barker);
-- codemd: end


procedure Watchdog is
   myname   : constant toolkit.logs.Source_Name_Type := "main  ";
   Reported : Boolean := False;
begin
   toolkit.logs.logger.Put_Line
     ("13_watchdog " & toolkit.version_string & toolkit.bd & " "
      & toolkit.bt & ": barker stops after 10 s, watchdog should fire"
      & " about 0.5 s later", source => myname);
   loop
      delay until Clock + Seconds (1);
      if toolkit.watchdog.Fired and then not Reported then
         Reported := True;
         toolkit.logs.logger.Put_Line
           ("main sees watchdog fired, total misses"
            & toolkit.watchdog.Total_Misses'Image, source => myname);
      end if;
   end loop;
end Watchdog;
