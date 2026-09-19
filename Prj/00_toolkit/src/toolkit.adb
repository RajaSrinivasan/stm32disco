package body toolkit is
   pragma SPARK_Mode (On);
   function Convert (c : centigrade_type) return fahrenheit_type is
      result : Float := float (c) * 9.0 / 5.0;
   begin
      return fahrenheit_type (result + 32.0);
   end Convert;
   function Convert (f : fahrenheit_type) return centigrade_type is
      result : Float := float (f) - 32.0;
   begin
      return centigrade_type (result * 5.0 / 9.0);
   end Convert;
end toolkit;
