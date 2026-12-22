------------------------------------------------------------------------------
--  STM32F407 internal Flash: unlock, wait for BSY, sector erase, word and
--  halfword program, lock, and instruction/data cache handling.
--
--  Addresses are the 1 MiB device window 0x0800_0000 .. 0x080F_FFFF.
--  Callers that must not touch a region (for example a NOVRAM window)
--  check that region themselves before calling Erase_Sector or Program.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System.Storage_Elements;

package toolkit.flash is
   pragma SPARK_Mode (Off);

   type Status is (OK, Failed, Rejected, Timeout);

   Flash_Base  : constant Unsigned_32 := 16#0800_0000#;
   Flash_Limit : constant Unsigned_32 := 16#0810_0000#;  --  exclusive
   Last_Sector : constant Unsigned_32 := 11;

   function In_Flash (Address, Length : Unsigned_32) return Boolean;
   function Sector_Start (Index : Unsigned_32) return Unsigned_32;
   function Sector_Size (Index : Unsigned_32) return Unsigned_32;

   function Byte_At (Address : Unsigned_32) return Unsigned_8;
   function Halfword_At (Address : Unsigned_32) return Unsigned_16;
   function Word_At (Address : Unsigned_32) return Unsigned_32;

   procedure Read
     (Address : Unsigned_32;
      Data    : out System.Storage_Elements.Storage_Array);

   procedure Erase_Sector (Index : Unsigned_32; Outcome : out Status);

   procedure Begin_Program (Outcome : out Status);
   procedure End_Program;

   procedure Program_Word
     (Address : Unsigned_32;
      Value   : Unsigned_32;
      Outcome : out Status);

   procedure Program_Halfword
     (Address : Unsigned_32;
      Value   : Unsigned_16;
      Outcome : out Status);

   procedure Program
     (Address : Unsigned_32;
      Data    : System.Storage_Elements.Storage_Array;
      Outcome : out Status);

end toolkit.flash;
