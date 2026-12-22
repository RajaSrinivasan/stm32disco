------------------------------------------------------------------------------
--  NOVRAM window from ld/novram_rom.ld. Hardware erase and program are
--  toolkit.flash. This package only names the banks and refuses an
--  operation that would leave sectors 10-11.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System.Storage_Elements;
with toolkit.flash;

package Novram_Map is
   pragma SPARK_Mode (Off);

   subtype Status is toolkit.flash.Status;
   OK       : constant Status := toolkit.flash.OK;
   Failed   : constant Status := toolkit.flash.Failed;
   Rejected : constant Status := toolkit.flash.Rejected;
   Timeout  : constant Status := toolkit.flash.Timeout;

   function Code_Flash_End return Unsigned_32;
   function Novram_Start return Unsigned_32;
   function Novram_Length return Unsigned_32;
   function Novram_End return Unsigned_32;
   function Bank_A_Start return Unsigned_32;
   function Bank_B_Start return Unsigned_32;
   function Bank_Size return Unsigned_32;

   function In_Novram (Address, Length : Unsigned_32) return Boolean;

   function Byte_At (Address : Unsigned_32) return Unsigned_8
     renames toolkit.flash.Byte_At;

   procedure Read
     (Address : Unsigned_32;
      Data    : out System.Storage_Elements.Storage_Array)
     renames toolkit.flash.Read;

   procedure Erase_Bank (Bank_Start : Unsigned_32; Outcome : out Status);

   procedure Begin_Program (Outcome : out Status)
     renames toolkit.flash.Begin_Program;
   procedure End_Program renames toolkit.flash.End_Program;

   procedure Program
     (Address : Unsigned_32;
      Data    : System.Storage_Elements.Storage_Array;
      Outcome : out Status);

   procedure Corrupt_Byte (Address : Unsigned_32; Outcome : out Status);

end Novram_Map;
