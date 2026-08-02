

with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces; use Interfaces;
with Interfaces.C ; use Interfaces.C ;

with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;

with toolkit.led;
pragma Elaborate (toolkit.led);
with toolkit.led.health ;
pragma Elaborate (toolkit.led.health) ;

with toolkit.logs;
pragma Elaborate (toolkit.logs);
with toolkit.messages ;
pragma Elaborate( toolkit.messages );
with toolkit.datalogs ; use toolkit.datalogs ;
pragma Elaborate( toolkit.datalogs );
with toolkit.adc ;
pragma Elaborate( toolkit.adc );
with serial_io;
with serial_io.Binary;
with getset ;
procedure Blog is
    myname : toolkit.logs.Source_Name_Type := "......";
    buffer : aliased System.Storage_Elements.Storage_Array(1..128) ;
    buflen : aliased System.Storage_Elements.Storage_Count ;

    Status : Int;

    raw : Int ;
    voltage : Interfaces.C.double ;

    vbat, temp : Unsigned_16 ;
    vbatf, tempf : Interfaces.C.double ;

   i : Integer ;

   binmsg : aliased toolkit.messages.Buffer (64) ;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.adc.Initialize_Onboard_Channels;
   loop  
      I := I + 1 ;
      if I > 3600
      then
         I := 1 ;
      end if ;
      toolkit.adc.Read (VBat , Temp ); 
      VBatf := double(toolkit.adc.Raw_To_Volts_Vbat (VBat)) ;
      TempF := double(toolkit.adc.Raw_To_Celsius (Temp));
      Status := getset.SetSensorsOnBoard (buffer(buffer'first)'Address , Int(buffer'length), 
                                         Int(vbat) , Int(temp) ,
                                         vbatf , tempf );
      if Status <= 0
      then
         toolkit.logs.logger.Put_Line
                    ("Error packing SensorsOnBoard" , source => myname);
      else
         toolkit.logs.logger.Put_Line
                    ("Packed Length " & Status'Image , source => myname);
         binmsg.Clear;
         toolkit.messages.Set( binmsg , buffer(buffer'first)'Address , Integer(Status) , 16#10# );
         toolkit.datalogs.Logger.Send (binmsg'access) ;
      end if ;

      delay 1.0 ;
   end loop ;

end Blog;
