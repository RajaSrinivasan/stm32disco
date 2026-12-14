------------------------------------------------------------------------------
--  Toolkit.Watchdog - software (task) watchdog, patterned after Toolkit.LED.
--
--  Just with-ing this package enables it: its body declares a library-level
--  Monitor task that starts when the package is elaborated, the same way
--  toolkit.led.health starts the green health blinker. No call is needed to
--  start it.
--
--  Every task that wants to be watched calls Bark at 10 Hz (every 100 ms).
--  Enrolment is automatic: the first Bark from a task enrols it, keyed by
--  Ada.Task_Identification.Current_Task. The runtime (Jorvik profile,
--  embedded-stm32f4) cannot enumerate tasks, so a task that never barks is
--  never watched; barking once is the only enrolment step.
--
--  Every 100 ms the Monitor counts, for each enrolled task, every expected
--  bark that did not arrive (a bark is missed when more than
--  Bark_Period + Grace has gone by since the last one). Misses are added up
--  over all tasks and are never forgotten. When the total reaches
--  Miss_Limit (5) the watchdog fires:
--    * the event and each task's bark/miss counts are logged through
--      toolkit.logs (USART2, PA2/PA3, 115200) at CRITICAL level
--    * the Orange LED (PD13) blinks at 4 Hz, for ever
--    * optionally (off by default, see Enable_Hardware_Reset) the hardware
--      IWDG is started and never refreshed, so the board resets.
--  A fired watchdog latches: only a reset clears it.
--
--  Do not call Bark from a protected operation or an interrupt handler: the
--  first Bark of a task writes a log line, which is potentially blocking.
------------------------------------------------------------------------------
with Ada.Real_Time;

package Toolkit.Watchdog is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;

   -- codemd: begin segment=wdparams caption="Watchdog parameters"
   Bark_Period : constant Ada.Real_Time.Time_Span :=
     Ada.Real_Time.Milliseconds (100);                 --  10 Hz
   Grace       : constant Ada.Real_Time.Time_Span :=
     Ada.Real_Time.Milliseconds (50);                  --  jitter allowance
   Miss_Limit  : constant := 5;    --  total misses, all tasks, to fire
   Max_Tasks   : constant := 8;    --  enrolment table size
   Blink_Half_Period : constant Ada.Real_Time.Time_Span :=
     Ada.Real_Time.Milliseconds (125);                 --  Orange LED, 4 Hz
   -- codemd: end

   -- codemd: begin segment=wdintf caption="Watchdog interface"
   procedure Bark (Name : String := "");
   --  "I am healthy". Call at 10 Hz from every task to be watched.
   --  The first call enrols the calling task. Name (first 6 characters) is
   --  used in the logs; it is taken from the first call only. Without a
   --  name the task is logged as taskNN.

   procedure Retire;
   --  The calling task stops being watched (a planned stop, not a fault).

   procedure Enable_Hardware_Reset (After : Duration := 5.0);
   --  Off by default. When enabled, a fired watchdog keeps logging and
   --  blinking for After seconds and then starts the hardware IWDG
   --  (about 100 ms timeout) without refreshing it, so the MCU resets.
   --  The IWDG cannot be stopped once started, which is why it is only
   --  started after the software watchdog has fired.

   function Fired return Boolean;
   function Total_Misses return Natural;
   function Enrolled_Count return Natural;
   -- codemd: end

end Toolkit.Watchdog;
