with System;       use System;
with Interfaces ; use Interfaces ;
with Interfaces.C; use Interfaces.C;

--  Ada view of the nanopb shim in c_src/shim.c. Shared with the Linux
--  companion in 98_Utils/12_spiproj.
package getset is

   function SetTimestamp
     (buffer      : System.Address;
      buflen      : int;
      yy, mm, dd  : int;
      hh, min, ss : int) return int
   with Import => True, Convention => C, External_name => "SetTimestamp";

   function GetTimestamp
     (buffer      : System.Address;
      buflen      : int;
      yy, mm, dd  : out int;
      hh, min, ss : out int) return int
   with Import => True, Convention => C, External_name => "GetTimestamp";

   -- codemd: begin segment=getsetweather caption="Pack and unpack a weather sample"
   function SetWeather
     (buffer        : System.Address;
      buflen        : int;
      yy, mm, dd    : int;
      hh, min, ss   : int;
      sample        : Unsigned_32;
      seconds       : Unsigned_32;
      temp_c100     : Integer_32;
      pressure_pa   : Unsigned_32;
      humidity_p100 : Unsigned_32;
      sd_ok         : int) return int
   with Import => True, Convention => C, External_name => "SetWeather";

   function GetWeather
     (buffer        : System.Address;
      buflen        : int;
      yy, mm, dd    : out int;
      hh, min, ss   : out int;
      sample        : out Unsigned_32;
      seconds       : out Unsigned_32;
      temp_c100     : out Integer_32;
      pressure_pa   : out Unsigned_32;
      humidity_p100 : out Unsigned_32;
      sd_ok         : out int) return int
   with Import => True, Convention => C, External_name => "GetWeather";
   -- codemd: end
end getset;
