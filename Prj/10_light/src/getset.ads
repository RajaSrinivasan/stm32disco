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

   function SetLight
     (buffer      : System.Address;
      buflen      : int;
      ch0, ch1    : Unsigned_32 ;
      lux, luxir  : Interfaces.C.double ) return int
   with Import => True, Convention => C, External_name => "SetLight";

   function GetLight
     (buffer      : System.Address;
      buflen      : int;
      ch0, ch1    : out Unsigned_32 ;
      lux, luxir  : out Interfaces.C.double ) return int
   with Import => True, Convention => C, External_name => "GetLight";

   function SetLightConfig
     (buffer      : System.Address;
      buflen      : int;
      gain        : Unsigned_32 ;
      inttime     : Interfaces.C.double ) return int
   with Import => True, Convention => C, External_name => "SetLightConfig";

   function GetLightConfig
     (buffer      : System.Address;
      buflen      : int;
      gain        : Unsigned_32 ;
      inttime     : Interfaces.C.double )  return int
   with Import => True, Convention => C, External_name => "GetLightConfig";
end getset;
