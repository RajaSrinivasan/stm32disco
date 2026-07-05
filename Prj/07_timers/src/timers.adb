with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info; use GNAT.Source_Info;

with toolkit.logs ;
pragma Elaborate(toolkit.logs);

with toolkit.timers ;
pragma Elaborate(toolkit.timers);

with cb ;
procedure Timers is
   myname     : toolkit.logs.Source_Name_Type := "......";
begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.timers.SetupBasic (toolkit.timers.basic_2 , cb.LED_Toggle_Callback'Access );
   loop
      toolkit.logs.logger.Put_Line
        ("Main " & cb.LED_Toggle_Count'Image , source => myname );
      delay 15.0 ;
   end loop ;
end Timers;
