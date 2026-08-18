with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces.C ; use Interfaces.C ;

with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;

with toolkit.led;
pragma Elaborate (toolkit.led);
with toolkit.led.health ;
pragma Elaborate (toolkit.led.health) ;
with toolkit.logs;
pragma Elaborate (toolkit.logs);

with getset ;
procedure nanopbtest is
    myname : toolkit.logs.Source_Name_Type := "......";
    buffer : aliased System.Storage_Elements.Storage_Array(1..512) ;
    buflen : aliased System.Storage_Elements.Storage_Count ;

    Status : Int;

    raw : Int ;
    voltage : Interfaces.C.double ;

    vbat, temp : Int ;
    vbatf, tempf : Interfaces.C.double ;

   i : Integer ;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');

   loop  
      I := I + 1 ;
      if I > 3600
      then
         I := 1 ;
      end if ;
      Status := getset.SetAnalogInput (buffer(buffer'first)'Address , Int(buffer'length), Int(i) , Interfaces.C.double(2*i) );
      if Status <= 0
      then
          toolkit.logs.logger.Put_Line
                    ("Error packing" , source => myname);
      else
          toolkit.logs.logger.Put_Line
                    ("Packed Length " & Status'Image , source => myname);
          status := getset.GetAnalogInput (buffer(buffer'first)'Address , Status , raw , voltage );
          if Status < 0
          then
            toolkit.logs.logger.Put_Line
                  ("Error unpacking" , source => myname);
          else
            toolkit.logs.logger.Put_Line
                  ("Raw " & raw'image & " Voltage " & voltage'Image , source => myname);
          end if ;
      end if ;

-- codemd: begin  segment=pbusage caption="Convert raw data to protobuf"
      Status := getset.SetSensorsOnBoard (buffer(buffer'first)'Address , Int(buffer'length), 
                                         Int(3 * i ) , Int( 4 * i ) ,
                                         Interfaces.C.double(5*i) , Interfaces.C.double(6 * i) );
      if Status <= 0
      then
          toolkit.logs.logger.Put_Line
                    ("Error packing SensorsOnBoard" , source => myname);
      else
          toolkit.logs.logger.Put_Line
                    ("Packed Length " & Status'Image , source => myname);

          status := getset.GetSensorsOnBoard (buffer(buffer'first)'Address , Status , vbat , temp , vbatf , tempf );
          if Status < 0
          then
            toolkit.logs.logger.Put_Line
                  ("Error unpacking SensorsOnBoard " , source => myname);
          else
            toolkit.logs.logger.Put_Line
                  ("VBat " & Vbat'Image & "VBatf " & VBatf'Image , source => myname );

            toolkit.logs.logger.Put_Line                  
                  ("Temp " & Temp'Image & "Tempf " & Tempf'Image , source => myname);
          end if ;
      end if ;
-- codemd: end
      delay 1.0 ;
   end loop ;

end nanopbtest;
