------------------------------------------------------------------------------
--  11_0: SD card only.
--
--  Brings up SPI2 and the microSD card (11_shared: SPI_Bus, SD_SPI,
--  SD_Volume, SD_Log) and every 5 seconds appends one row
--
--      sample,uptime_ms
--
--  to /sd/SAMPLES.CSV. No BME280, no binary datalogs: this is the smallest
--  program that exercises the SD path, for debugging the card on its own.
--
--  Text log: toolkit.logs on USART2 (PA2/PA3, 115200 8N1).
--  LEDs: green is the toolkit health blinker (program alive).
--        red on steady: SD card init or mount failed (the log line says
--        which: CARD_FAILED or MOUNT_FAILED); red while a write fails.
--        orange blinks after each row written.
--
--  The same source is linked at 0x08010000 by 11_3_sdcard_boot.
------------------------------------------------------------------------------

with Ada.Real_Time;     use Ada.Real_Time;
with Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;

with STM32.Board; use STM32.Board;
with stm32.Device; use stm32.Device;
with stm32.gpio; use stm32.gpio;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs; use toolkit.logs;

with file_io ; 
with filesystem.FAT ;

with SD_Log;
with toolkit.spi;

--codemd: begin segment=borrow caption="Borrow the ability to update date and time"
with toolkit.datalogs; use toolkit.datalogs;
with services ;
--codemd: end

procedure sdapp is

   use type SD_Log.Status;

   myname : toolkit.logs.Source_Name_Type := "......";

   ChipSelect : GPIO_Point renames PB12 ;
   Period    : constant Time_Span := Seconds (5);
   File_Path : constant String := "/sd/SAMPLES.CSV";
   Header    : constant String := "sample,uptime_ms" & ASCII.LF;

   Status : SD_Log.Status;
   Sample : Natural := 0;
   Start  : Time;
   Next   : Time;

   procedure Log (Text : String; Level : message_level_type := INFORMATIONAL)
   is
   begin
      toolkit.logs.logger.Put_Line (Text, level => Level, source => myname);
   end Log;

   function Img (Value : Natural) return String is
     (Trim (Value'Image, Ada.Strings.Left));

   -- codemd: begin segment=sdappload caption="Read the app name from a file"
   procedure LoadAppName is
      use file_io ;
      AppNamePath : constant String := "/sd/APPNAME.TXT" ;
      AppNamePathLC : constant String := "/sd/appname.txt" ;
      AppNameLine : String(1..40) := (others => '?' ); 
      AppNameLen : file_io.File_Size := 0 ;

      Code   : file_io.Status_Code;
      appnameFile : file_io.File_Descriptor ;
      appnamePtr : Integer ;
      mynamePtr : Integer := 1 ;
   begin
      Code := file_io.Open (appnameFile, AppNamePath , file_io.Read_Only);
      if Code /= file_io.OK
      then
         Log( "Unable to open AppName file");
         return ;
      end if ;
      AppNameLen := file_io.Read( appnameFile , 
                                  AppNameLine(1)'Address , 
                                  AppNameLine'Length );
      if AppNameLen < 1
      then
         Log( "Empty AppName");
         file_io.Close( appnameFile );
      end if ;
      Log( "AppName read as " & AppNameLine );
      if Ada.Strings.Fixed.Index( AppNameLine , "AppName: ") /= 1
      then
         Log("Missing Keyword") ;
      else
         -- Extract the Appname
         -- codemd: skipbegin
         appnamePtr := 10 ;
         loop
            if AppNameLine(appnamePtr) /= '?'
            then
               myname(mynamePtr) := AppNameLine(appnamePtr) ;
               if mynamePtr = myname'Last
               then
                  exit ;
               else
                  mynamePtr := mynamePtr + 1;
                  appnamePtr := appnamePtr + 1 ;
               end if ;
            else
               exit ;
            end if ;
         end loop ;
         -- codemd: skipend
      end if ;
      file_io.Close( appnameFile );
   end LoadAppName;
   -- codemd: end
begin

   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   Initialize_LEDs;
   toolkit.datalogs.SetProcessor( services.processor'access );
   toolkit.spi.Initialize ;
   delay until Clock + Milliseconds (200);

   SD_Log.Initialize (ChipSelect'access ,Status ) ;

   if Status /= SD_Log.OK then
      loop
         Log ("SD card " & Status'Image & ". nothing is logged", CRITICAL);
         delay until Clock + Seconds (10);
      end loop;
   end if;
   Log ("SD card mounted. logging to " & File_Path);
   LoadAppName ;
   Log ("Application Name Set to " & myname );

   Start := Clock;
   Next  := Start;

   loop
      Sample := Sample + 1;
      declare
         Uptime_Ms : constant Natural :=
           Natural (To_Duration (Clock - Start) * 1000);
         Row : constant String :=
           Img (Sample) & "," & Img (Uptime_Ms) & ASCII.LF;
      begin
         SD_Log.Append (Header, Row, Status, File_Path => File_Path);
         if Status /= SD_Log.OK then
            Log("Line Append Failure " & Status'Image );
         end if;

         Log ("Sample " & Img (Sample) & " uptime_ms=" & Img (Uptime_Ms)
              & " SD=" & Status'Image,
              (if Status = SD_Log.OK then INFORMATIONAL else ERROR));
      end;

      delay until Clock + Milliseconds (80);

      Next := Next + Period;
      delay until Next;
   end loop;

   
end sdapp ;
