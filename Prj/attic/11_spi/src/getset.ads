with System;       use System;
with Interfaces ; use Interfaces ;
with Interfaces.C; use Interfaces.C;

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


function SetWeather
     (buffer      : System.Address;
      buflen      : int;
      sample, seconds : Unsigned_32 ;
      temp_c100 : int ;
      pressure_pa : Unsigned_32 ;
      humidity_p100 : Unsigned_32 ) return int
   with Import => True, Convention => C, External_name => "SetWeather";

   function GetWeather
     (buffer      : System.Address;
      buflen      : int;
      sample, seconds : Unsigned_32 ;
      temp_c100 : int ;
      pressure_pa : Unsigned_32 ;
      humidity_p100 : Unsigned_32 ) return int
   with Import => True, Convention => C, External_name => "GetWeather";


end getset;
