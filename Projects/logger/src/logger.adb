with support.rtclsi ;
with support.rng ;
with support.led ; use support.led;
pragma Elaborate(support.led) ;
with support.crc ;

procedure Logger is
   patternstr : constant String := "This supports the logger application. " ;
   ptr : Integer := patternstr'First ;
   procedure Increment_Ptr is
   begin
      if ptr < patternstr'Last then
         ptr := ptr + 1 ;
      else
         ptr := patternstr'First ;
      end if ;
   end Increment_Ptr ;
begin
   support.rtclsi.Set_Date (Year => 26, Month => 03, Day => 18, Weekday => 2) ;
   loop
      support.led.LED_Parameters.Set_Pattern( green_led_id , 'G' ,  0.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( red_led_id , 'R' ,  1.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( blue_led_id , 'B' ,  2.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( orange_led_id , 'O' ,  3.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( status_led_id , 'S' ,  4.5 ) ; Increment_Ptr ;
      delay 10.0 ;
      support.led.LED_Parameters.Set_Pattern( green_led_id , ASCII.NUL ,  0.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( red_led_id , ASCII.NUL ,  1.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( blue_led_id , ASCII.NUL ,  2.5 ) ; Increment_Ptr ; 
      support.led.LED_Parameters.Set_Pattern( orange_led_id , ASCII.NUL ,  3.5 ) ; Increment_Ptr ;
      support.led.LED_Parameters.Set_Pattern( status_led_id , ASCII.NUL ,  4.5 ) ; Increment_Ptr ;
      delay 1.0 ;
   end loop ;
end Logger;
