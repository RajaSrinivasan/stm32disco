with support.rtclsi ;

with support.led ; use support.led;
pragma Elaborate(support.led) ;

with support.cli ;
with cmd ;
pragma Elaborate(support.cli) ;

with support.logs ;
pragma Elaborate(support.logs) ;

with support.services ;
pragma Elaborate(support.services) ;

procedure Logger is
begin

   -- codemd: begin segment=rtcinit caption="Simple calendar using onboard RTC"
   support.rtclsi.Set_Date (Year => 26, Month => 03, Day => 19, 
                            Weekday => 3) ;
   support.rtclsi.Set_Time (Hour => 10, Minute => 50 , Second => 0) ;
   -- codemd: end

   -- codemd: begin segment=ledtask caption="Independent parallel operation of the LEDs"
   support.led.LED_Parameters.Set_Pattern( green_led_id , 'G' ,  0.5 ) ; 
   support.led.LED_Parameters.Set_Pattern( red_led_id , 'R' ,  1.5 ) ; 
   support.led.LED_Parameters.Set_Pattern( blue_led_id , 'B' ,  2.5 ) ; 
   support.led.LED_Parameters.Set_Pattern( orange_led_id , 'O' ,  3.5 ) ; 
   support.led.LED_Parameters.Set_Pattern( status_led_id , 'S' ,  4.5 ) ; 
   -- codemd: end
   
   -- codemd: begin segment=loggingmain caption="Simple and boring logging"
   loop
      support.logs.Put_Line( "Current time is: " & 
                             support.rtclsi.Get_Time ) ;
      delay 2.0 ;
   end loop ;
   -- codemd: end

end Logger;
