------------------------------------------------------------------------------
--  Barker: the one worker task of the 13_watchdog demo.
--
--  It barks at 10 Hz for Healthy_Barks barks (10.0 s) and then "fails":
--  it stays alive but never barks again, so toolkit.watchdog counts one
--  missed bark every 100 ms and fires after the fifth, about 0.5 s later.
------------------------------------------------------------------------------
package Barker is
   pragma Elaborate_Body;

   Healthy_Barks : constant := 100;   --  100 barks at 10 Hz = 10 s

end Barker;
