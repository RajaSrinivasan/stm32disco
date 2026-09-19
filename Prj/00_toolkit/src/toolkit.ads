pragma Ada_2022;
with System;
with gnat.Source_Info;
with Interfaces;

package Toolkit is
   pragma SPARK_Mode (On);

   version_string : constant String := "0.1.0 ";
   bd             : constant String := gnat.source_info.Compilation_Date;
   bt             : constant String := gnat.source_info.Compilation_Time;

   crlf : constant String := ASCII.CR & ASCII.LF;
   tab  : constant String := ASCII.HT & " - ";

   type block_32 is array (integer range <>) of Interfaces.Unsigned_32;
   type Block_32_Ptr is access Block_32;

   type block_8 is array (integer range <>) of Interfaces.Unsigned_8;
   type Block_8_Ptr is access Block_8;

   flash_start : System.Address;
   pragma Import (Asm, flash_start, "__flash_start");

   flash_end : System.Address;
   pragma Import (Asm, flash_end, "__flash_end");

   data_start : System.Address;
   pragma Import (Asm, data_start, "__data_start");

   data_end : System.Address;
   pragma Import (Asm, data_end, "__data_end");

   bss_start : System.Address;
   pragma Import (Asm, bss_start, "__bss_start");

   bss_end : System.Address;
   pragma Import (Asm, bss_end, "__bss_end");

   type centigrade_type is new Float;
   type fahrenheit_type is new Float;

   --  Both conversions scale by at most 9/5 before adding an offset, so an
   --  input of this magnitude keeps every intermediate inside Float'Range
   --  (Float'Last is about 3.4E38). Without a bound the products are simply
   --  unprovable: the types are unconstrained Float.
   Convert_Limit : constant := 1.0E37;

   function Convert (c : centigrade_type) return fahrenheit_type
   with Pre => abs c <= Convert_Limit;

   function Convert (f : fahrenheit_type) return centigrade_type
   with Pre => abs f <= Convert_Limit;

end Toolkit;
