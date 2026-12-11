------------------------------------------------------------------------------
--  11_1: BME280 weather sensor only.
--
--  Brings up SPI2 and the BME280 (11_shared: SPI_Bus, BME280,
--  Weather_Sample) and every 10 seconds logs temperature, pressure and
--  humidity as a text line. No SD card, no binary datalogs.
--
--  Text log: toolkit.logs on USART2 (PA2/PA3, 115200 8N1).
--  LEDs: green is the toolkit health blinker (program alive).
--        red on steady: BME280 init failed or wrong chip id.
--        orange blinks after each sample.
--
--  The same source is linked at 0x08010000 by 11_4_weather_boot.
------------------------------------------------------------------------------

with Ada.Real_Time;     use Ada.Real_Time;
with Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;

with STM32.Board; use STM32.Board;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs; use toolkit.logs;

with BME280;         use BME280;
with SPI_Bus;
with Weather_Sample; use Weather_Sample;

procedure Weather_Sensor is

   myname : toolkit.logs.Source_Name_Type := "......";

   Period : constant Time_Span := Seconds (10);

   Sensor    : BME280_Sensor;
   BME_Error : Boolean;

   Sample : Natural := 0;
   Start  : Time;
   Next   : Time;

   procedure Log (Text : String; Level : message_level_type := INFORMATIONAL)
   is
   begin
      toolkit.logs.logger.Put_Line (Text, level => Level, source => myname);
   end Log;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   Initialize_LEDs;

   SPI_Bus.Initialize;

   Initialize (Sensor, BME_Error);
   if BME_Error or else Get_Chip_ID (Sensor) /= Chip_ID (Expected_Chip_ID) then
      Turn_On (Red_LED);
      loop
         Log ("BME280 init failed. chip id "
              & Get_Chip_ID (Sensor)'Image, CRITICAL);
         delay until Clock + Period;
      end loop;
   end if;

   Set_Hum_Precision (Sensor, Standard_Resolution);
   Set_Temp_Precision (Sensor, Standard_Resolution);
   Set_Press_Precision (Sensor, Standard_Resolution);
   Set_Time_Standby (Sensor, 125.0);
   Set_Power_Mode (Sensor, Normal);
   Log ("BME280 ready");

   delay until Clock + Milliseconds (200);

   Start := Clock;
   Next  := Start;

   loop
      Sample := Sample + 1;
      declare
         --  Temperature first: it refreshes the T_Fine value that the
         --  pressure and humidity compensation use.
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
         Turn_On (Orange_LED);
         Log ("Sample " & Trimmed (R.Sample)
              & " T=" & Fixed_2 (R.Temp_C100)
              & "C P=" & Trimmed (R.Pressure_Pa)
              & "Pa H=" & Fixed_2 (R.Humidity_P100) & "%");
      end;

      delay until Clock + Milliseconds (80);
      Turn_Off (Orange_LED);

      Next := Next + Period;
      delay until Next;
   end loop;
end Weather_Sensor;
