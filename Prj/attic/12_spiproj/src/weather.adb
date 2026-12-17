------------------------------------------------------------------------------
--  Weather monitor: BME280 and microSD card on SPI2.
--
--  Every 10 seconds the BME280 is read and the sample goes three ways:
--    * a text line through toolkit.logs (USART2, PA2/PA3)
--    * a row appended to WEATHER.CSV on the SD card (SD_Log)
--    * a nanopb Weather record through toolkit.datalogs (USART3, PB10/PB11)
--      as message type Toolkit.Packets.msg_Weather
--
--  The host companion (98_Utils/12_spiproj) decodes the binary records and
--  periodically sends Msg_DateTime, which services.processor applies to
--  the RTC, so the timestamps in the records follow the host clock.
--
--  LEDs: green is the toolkit health blinker. Orange blinks after each
--  SD row. Red is on while the card is missing or a write failed.
------------------------------------------------------------------------------

with Ada.Real_Time;           use Ada.Real_Time;
with Ada.Strings.Fixed;       use Ada.Strings.Fixed;
with GNAT.Source_Info;        use GNAT.Source_Info;
with System.Storage_Elements; use System.Storage_Elements;
with Interfaces;              use Interfaces;
with Interfaces.C;            use Interfaces.C;

with HAL;         use HAL;
with STM32.Board;  use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO;   use STM32.GPIO;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs;     use toolkit.logs;
with Toolkit.Packets;
with toolkit.rtclsi;
with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);
with toolkit.spi;

with BME280; use BME280;
with SPI_Bus;
with SD_Log;
with Weather_Sample; use Weather_Sample;
with getset;
with services;

procedure Weather is

   use type SD_Log.Status;

   myname : toolkit.logs.Source_Name_Type := "......";

   Period : constant Time_Span := Seconds (10);

   --  PD8 is the BME280 chip-select (library-level aliased GPIO_Point).
   BME_CS    : GPIO_Point renames PD8;
   Sensor    : BME280_Sensor;
   BME_Error : Boolean;

   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   binmsg : toolkit.messages.BufferPtr := new toolkit.messages.Buffer;

   SD_Status : SD_Log.Status;
   Sample    : Natural := 0;
   Start     : Time;
   Next      : Time;

   procedure Log (Text : String; Level : message_level_type := INFORMATIONAL)
   is
   begin
      toolkit.logs.logger.Put_Line (Text, level => Level, source => myname);
   end Log;

   -- codemd: begin segment=weatherbin caption="Send the sample as a binary record"
   procedure Send_Record (R : Reading; SD_Ok : Boolean) is
      Status         : Int;
      yy, mm, dd, wd : UInt8;
      hh, min, ss    : UInt8;
   begin
      toolkit.rtclsi.Get_Date (yy, mm, dd, wd);
      toolkit.rtclsi.Get_Time (hh, min, ss);
      Status :=
        getset.SetWeather
          (buffer (buffer'First)'Address, Int (buffer'Length),
           Int (yy) + 2000, Int (mm), Int (dd),
           Int (hh), Int (min), Int (ss),
           Unsigned_32 (R.Sample), Unsigned_32 (R.Seconds),
           Integer_32 (R.Temp_C100), Unsigned_32 (R.Pressure_Pa),
           Unsigned_32 (R.Humidity_P100), (if SD_Ok then 1 else 0));
      if Status <= 0 then
         Log ("Error packing Weather values", ERROR);
         return;
      end if;
      binmsg.Clear;
      toolkit.messages.Set
        (binmsg.all,
         buffer (buffer'First)'Address,
         Integer (Status),
         Toolkit.Packets.msg_Weather);
      toolkit.datalogs.Logger.Send (binmsg);
   end Send_Record;
   -- codemd: end

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.datalogs.SetProcessor (services.processor'Access);
   Initialize_LEDs;

   SPI_Bus.Initialize;
   toolkit.spi.Initialize_Cs (BME_CS'Access);

   -- codemd: begin segment=weatherinit caption="Bring up the BME280 and the SD card"
   Initialize (Sensor, BME_CS'Access, BME_Error);
   if BME_Error or else Get_Chip_ID (Sensor) /= Chip_ID (Expected_Chip_ID) then
      Log ("BME280 init failed. chip id "
           & Get_Chip_ID (Sensor)'Image, CRITICAL);
      Turn_On (Red_LED);
      loop
         delay until Clock + Period;
         Log ("BME280 not available", CRITICAL);
      end loop;
   end if;

   Set_Hum_Precision (Sensor, Standard_Resolution);
   Set_Temp_Precision (Sensor, Standard_Resolution);
   Set_Press_Precision (Sensor, Standard_Resolution);
   Set_Time_Standby (Sensor, 125.0);
   Set_Power_Mode (Sensor, Normal);
   Log ("BME280 ready");

   delay until Clock + Milliseconds (200);

   SD_Log.Initialize (SD_Status);
   if SD_Status = SD_Log.OK then
      Log ("SD card mounted. logging to " & SD_Log.Path);
   else
      Log ("SD card " & SD_Status'Image & ". logging to serial only", ERROR);
      Turn_On (Red_LED);
   end if;
   -- codemd: end

   Start := Clock;
   Next  := Start;

   -- codemd: begin segment=weatherloop caption="Sample, store and send"
   loop
      Sample := Sample + 1;
      declare
         --  Temperature first: it refreshes the T_Fine value that the
         --  pressure and humidity compensation use. Ada does not fix the
         --  evaluation order of actual parameters, so read them in turn.
         T : constant Temperature := Get_Temperature (Sensor);
         P : constant Pressure    := Get_Pressure (Sensor);
         H : constant Humidity    := Get_Humidity (Sensor);
         R : constant Reading :=
           To_Reading
             (Sample  => Sample,
              Seconds => Natural ((Clock - Start) / Seconds (1)),
              T       => T,
              P       => P,
              H       => H);
      begin
         if SD_Log.Ready then
            SD_Log.Append (CSV_Header, CSV_Row (R), SD_Status);
            if SD_Status = SD_Log.OK then
               Turn_Off (Red_LED);
               Turn_On (Orange_LED);
            else
               Turn_On (Red_LED);
            end if;
         end if;

         Log ("Sample " & Trimmed (R.Sample)
              & " T=" & Fixed_2 (R.Temp_C100)
              & "C P=" & Trimmed (R.Pressure_Pa)
              & "Pa H=" & Fixed_2 (R.Humidity_P100)
              & "% SD=" & SD_Status'Image,
              (if SD_Status = SD_Log.OK or else not SD_Log.Ready
               then INFORMATIONAL else ERROR));

         Send_Record (R, SD_Ok => SD_Status = SD_Log.OK);
      end;

      delay until Clock + Milliseconds (80);
      Turn_Off (Orange_LED);

      Next := Next + Period;
      delay until Next;
   end loop;
   -- codemd: end
end Weather;
