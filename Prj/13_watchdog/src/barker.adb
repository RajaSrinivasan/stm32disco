with Ada.Real_Time; use Ada.Real_Time;

with toolkit.logs;
with toolkit.watchdog;
pragma Elaborate (toolkit.watchdog);   --  Registry exists before we bark

package body Barker is

   myname : constant toolkit.logs.Source_Name_Type := "barker";

   --  Library-level task (the Jorvik profile has No_Task_Hierarchy)
   task Worker;

   -- codemd: begin segment=barker caption="A task that barks, then stops"
   task body Worker is
      Next : Time := Clock;
   begin
      toolkit.logs.logger.Put_Line
        ("barking at 10 Hz; will stop after" & Natural'Image (Healthy_Barks)
         & " barks", source => myname);
      for N in 1 .. Healthy_Barks loop
         toolkit.watchdog.Bark (myname);   --  first call enrols this task
         Next := Next + toolkit.watchdog.Bark_Period;
         delay until Next;
      end loop;
      toolkit.logs.logger.Put_Line
        ("simulated fault: no more barks", level => toolkit.logs.WARNING,
         source => myname);
      loop
         --  Alive but silent: this is the fault the watchdog must catch.
         delay until Clock + Seconds (60);
      end loop;
   end Worker;
   -- codemd: end

end Barker;
