with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with GNAT.Source_Info ; use GNAT.Source_Info ;
with Interfaces; use Interfaces;
with hex ; use hex ;

with hal.i2c ; use hal.i2c ;
with stm32.GPIO;
with stm32.i2c; use stm32.i2c;
with stm32.board; use stm32.board;

with toolkit ; use toolkit ;

with toolkit.led ;
with toolkit.led.health ;
pragma Elaborate (toolkit.led.health) ;

with toolkit.logs; use toolkit.logs ;
pragma Elaborate( toolkit.logs );
WITH STTS22H ; use STTS22H ;
pragma Elaborate( stts22h );

procedure I2cnet is
    myname : toolkit.logs.Source_Name_Type := "......";
    t : stts22h.Temperature_Type ;
    tf : toolkit.fahrenheit_type ;

    s : hal.i2c.i2c_status ;
    low,high : Unsigned_8 ;
    who,ctrl : Unsigned_8 ;
begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   stts22h.Setup( s );
   toolkit.logs.logger.Put_Line
                    ("STTS22H Setup Status " & s'Image , source => myname);   
   loop
      stm32.GPIO.Toggle(stm32.board.Orange_LED) ;
      who := stts22h.WhoRU (s) ;
      toolkit.logs.logger.Put_Line
                    ("STTS22H Status " & s'Image & " Who " & hex.Image(who) , source => myname);   
      ctrl := stts22h.Ctrl(s);
      toolkit.logs.logger.Put_Line
                    ("STTS22H Ctrl " & s'Image & " Ctrl " & hex.Image(ctrl) , source => myname);   
      --t := stts22h.Read (s,low, high ) ;
      t := stts22h.Read (s) ;
      tf := toolkit.Convert( centigrade_type( t ) );
      toolkit.logs.logger.Put_Line
                    ("STTS22H Status " & s'Image & " value " & t'Image &
                     " or in deg F " & tf'image  
                     -- " " & low'Image & " " & high'Image 
                     ,source => myname);

      delay 1.0 ;
   end loop ;
end I2cnet;
