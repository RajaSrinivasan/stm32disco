------------------------------------------------------------------------------
--  STM32F407 internal Flash driver for the NOVRAM window (sectors 10-11).
--  Unlock, wait for BSY, sector erase, word/halfword program, lock, and
--  instruction/data cache handling. Code sectors are never erased.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System.Storage_Elements;

package Flash_IF is
   pragma SPARK_Mode (Off);

   type Status is (OK, Failed, Rejected, Timeout);

   function Code_Flash_End return Unsigned_32;
   function Novram_Start return Unsigned_32;
   function Novram_Length return Unsigned_32;
   function Novram_End return Unsigned_32;
   function Bank_A_Start return Unsigned_32;
   function Bank_B_Start return Unsigned_32;
   function Bank_Size return Unsigned_32;

   function In_Novram (Address, Length : Unsigned_32) return Boolean;

   function Byte_At (Address : Unsigned_32) return Unsigned_8;
   function Halfword_At (Address : Unsigned_32) return Unsigned_16;
   function Word_At (Address : Unsigned_32) return Unsigned_32;

   procedure Read
     (Address : Unsigned_32;
      Data    : out System.Storage_Elements.Storage_Array);

   procedure Erase_Bank (Bank_Start : Unsigned_32; Outcome : out Status);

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

   --  Clear bits in an already programmed window (1 -> 0 only). Used by the
   --  demo to simulate Flash corruption without updating the stored CRC.
   procedure Corrupt_Byte
     (Address : Unsigned_32;
      Outcome : out Status);

end Flash_IF;
