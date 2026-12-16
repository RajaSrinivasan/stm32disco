------------------------------------------------------------------------------
--  One BME280 sample as scaled integers, and its text forms.
--
--  The values are kept as integers (hundredths of a degree, pascals,
--  hundredths of a percent) so that the CSV row on the SD card, the text
--  log and the nanopb record all carry the same numbers. embedded-stm32f4
--  has no Float_IO, so the fixed point text is formatted here.
------------------------------------------------------------------------------

with BME280;

package Weather_Sample is
   pragma SPARK_Mode (Off);

   type Reading is record
      Sample        : Natural := 0;   --  1, 2, 3 ...
      Seconds       : Natural := 0;   --  since the logger started
      Temp_C100     : Integer := 0;   --  0.01 degC
      Pressure_Pa   : Natural := 0;   --  Pa
      Humidity_P100 : Natural := 0;   --  0.01 %RH
   end record;

   function To_Reading
     (Sample  : Natural;
      Seconds : Natural;
      T       : BME280.Temperature;
      P       : BME280.Pressure;
      H       : BME280.Humidity) return Reading;

   CSV_Header : constant String :=
     "seconds,temp_c,pressure_pa,humidity_pct" & ASCII.LF;

   --  seconds,temp_c,pressure_pa,humidity_pct terminated by LF
   function CSV_Row (R : Reading) return String;

   --  Hundredths / 100 with a sign and exactly two decimal places
   function Fixed_2 (Hundredths : Integer) return String;

   --  Decimal image without the leading blank of 'Image
   function Trimmed (Value : Integer) return String;

end Weather_Sample;
