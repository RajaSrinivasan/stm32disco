with System;       use System;
with Interfaces.C; use Interfaces.C;

--  Ada import of the standardized updtime C shim. Existing applications keep
--  their current getset.SetTimestamp bindings; this package is the common
--  host/embedded interface for Prj/00_common/proto/updtime.proto.
--
--  The compilation unit is Updtime_Codec so it collides with neither the
--  host main Prj/98_Utils/10_light/src/updtime.adb nor the C shim object
--  file updtime_shim.o.
package Updtime_Codec is

   function Set
     (buffer      : System.Address;
      buflen      : int;
      yy, mm, dd  : int;
      hh, min, ss : int) return int
   with Import => True, Convention => C, External_Name => "SetUpdtime";

   function Get
     (buffer      : System.Address;
      buflen      : int;
      yy, mm, dd  : out int;
      hh, min, ss : out int) return int
   with Import => True, Convention => C, External_Name => "GetUpdtime";

end Updtime_Codec;
