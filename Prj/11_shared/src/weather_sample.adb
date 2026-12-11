package body Weather_Sample is
   pragma SPARK_Mode (Off);

   function To_Reading
     (Sample  : Natural;
      Seconds : Natural;
      T       : BME280.Temperature;
      P       : BME280.Pressure;
      H       : BME280.Humidity) return Reading
   is
      use BME280;
   begin
      --  Pressure is reported by the driver in hPa; the record is pascals.
      return
        (Sample        => Sample,
         Seconds       => Seconds,
         Temp_C100     => Integer (T / 0.01),
         Pressure_Pa   => Natural (P * 100.0),
         Humidity_P100 => Natural (H / 0.01));
   end To_Reading;

   function Trimmed (Value : Integer) return String is
      Img : constant String := Value'Image;
   begin
      if Img (Img'First) = ' ' then
         return Img (Img'First + 1 .. Img'Last);
      end if;
      return Img;
   end Trimmed;

   function Fixed_2 (Hundredths : Integer) return String is
      Mag  : constant Natural := abs Hundredths;
      Frac : constant Natural := Mag mod 100;
      Sign : constant String := (if Hundredths < 0 then "-" else "");
   begin
      return Sign & Trimmed (Mag / 100) & "."
        & (if Frac < 10 then "0" else "") & Trimmed (Frac);
   end Fixed_2;

   function CSV_Row (R : Reading) return String is
   begin
      return Trimmed (R.Seconds) & ","
        & Fixed_2 (R.Temp_C100) & ","
        & Trimmed (R.Pressure_Pa) & ","
        & Fixed_2 (R.Humidity_P100) & ASCII.LF;
   end CSV_Row;

end Weather_Sample;
