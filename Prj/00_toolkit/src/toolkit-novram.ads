------------------------------------------------------------------------------
--  Non-volatile store for STM32F407VG.
--
--  Values live in SRAM. Flash sectors 10-11 hold a versioned database
--  image: a header (name, when created, slot counts, contents CRC) and one
--  CRC-protected record per variable. A record may be a scalar or any
--  definite composite, including an Ada record.
--
--  Declare holders with toolkit.novram.slots (one instantiation per type), not one
--  package per variable. Console commands are in toolkit.novram.cli.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System;

package toolkit.novram is
   pragma SPARK_Mode (Off);

   Max_Slots   : constant := 16;
   Max_Key     : constant := 16;
   Max_Payload : constant := 64;

   --  Bump this when the on-Flash layout changes. A stored image with a
   --  different version is left intact. Initialize reports the mismatch,
   --  and later NOVRAM operations fail until Restore_Defaults.
   Design_Version : constant Unsigned_16 := 1;

   --  Reserved. Version 1 stores plaintext. A set bit means a future image
   --  this firmware cannot read. The banks are left intact; operations
   --  fail until an explicit wipe.
   Flag_Encrypted : constant Unsigned_16 := 2#0000_0000_0000_0001#;

   type Slot_Id is range 0 .. Max_Slots;

   type Slot_Status is
     (Uninitialized,
      Restored,
      Defaulted,
      CRC_Error,
      Persist_Failed,
      Mismatch);

   type Value_Kind is
     (Kind_Raw, Kind_Float, Kind_U32, Kind_I32, Kind_Bool, Kind_Record);

   type Stamp is record
      Year, Month, Day    : Unsigned_8 := 0;
      Hour, Minute, Second : Unsigned_8 := 0;
      Weekday              : Unsigned_8 := 0;
   end record;

   type Database_Info is record
      Name             : String (1 .. Max_Key) := (others => ' ');
      Name_Length      : Natural := 0;
      Version          : Unsigned_16 := Design_Version;
      Flags            : Unsigned_16 := 0;
      Slots_Available  : Natural := Max_Slots;
      Slots_Occupied   : Natural := 0;
      Sequence         : Unsigned_32 := 0;
      Contents_CRC     : Unsigned_32 := 0;
      Created          : Stamp;
      Last_Commit      : Stamp;
      First_Boot       : Boolean := True;
      Wiped            : Boolean := False;
      Mismatch         : Boolean := False;
      Mismatch_Bank    : Unsigned_32 := 0;
      Stored_Name      : String (1 .. Max_Key) := (others => ' ');
      Stored_Name_Length : Natural := 0;
      Stored_Version   : Unsigned_16 := 0;
      Stored_Flags     : Unsigned_16 := 0;
   end record;

   --  Name is the database identity stored in the header. A stored image
   --  with another name, another Design_Version, or non-zero flags is
   --  left intact. Initialize reports the mismatch; later operations fail
   --  until Restore_Defaults. Erased Flash (0xFF) is a first boot.
   --  STM32F407VG sectors 10 and 11. An application that uses this package
   --  must keep its linker script from placing code in that window.
   Bank_A_Start   : constant Unsigned_32 := 16#080C_0000#;
   Bank_B_Start   : constant Unsigned_32 := 16#080E_0000#;
   Bank_Size      : constant Unsigned_32 := 16#0002_0000#;
   Novram_Start   : constant Unsigned_32 := Bank_A_Start;
   Novram_Length  : constant Unsigned_32 := 16#0004_0000#;
   Novram_End     : constant Unsigned_32 := 16#0810_0000#;
   Code_Flash_End : constant Unsigned_32 := Novram_Start;

   function Byte_At (Address : Unsigned_32) return Unsigned_8;

   procedure Initialize (Name : String := "disco");

   function Initialized return Boolean;
   function Mismatched return Boolean;
   function Info return Database_Info;
   function Active_Bank return Unsigned_32;
   function Sequence return Unsigned_32;
   function First_Boot return Boolean;
   function Registered_Count return Natural;

   function Status_Of (Slot : Slot_Id) return Slot_Status;
   function Kind_Of (Slot : Slot_Id) return Value_Kind;
   function Key_Of (Slot : Slot_Id) return String;
   function CRC_Of (Slot : Slot_Id) return Unsigned_32;
   function Payload_Length (Slot : Slot_Id) return Natural;

   procedure Recall
     (Slot    : Slot_Id;
      Dest    : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status);

   procedure Commit_Value
     (Slot    : Slot_Id;
      Source  : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status);

   type Flash_Status is (OK, Failed, Rejected, Timeout);

   procedure Verify_All;
   --  Explicit wipe of both banks, then a snapshot of the declared defaults.
   --  This is the only path that clears a version, name, or flags mismatch.
   procedure Restore_Defaults;
   procedure Corrupt (Slot : Slot_Id; Outcome : out Flash_Status);

   function Find (Key : String) return Slot_Id;

   procedure Register
     (Key          : String;
      Kind         : Value_Kind;
      Default_Addr : System.Address;
      Length       : Natural;
      Slot         : out Slot_Id);

   --  Optional typed text codec used by toolkit.novram.cli. An application
   --  may install Item'Image for a record so nv get prints the Ada image.
   type Slot_Image_Fn is access function (Slot : Slot_Id) return String;
   type Slot_Parse_Fn is access procedure
     (Slot : Slot_Id; Text : String; Success : out Boolean);

   procedure Set_Text_Codec
     (Slot  : Slot_Id;
      Image : Slot_Image_Fn;
      Parse : Slot_Parse_Fn);

   function Image_Fn (Slot : Slot_Id) return Slot_Image_Fn;
   function Parse_Fn (Slot : Slot_Id) return Slot_Parse_Fn;

private

   type Key_String is record
      Length : Natural := 0;
      Text   : String (1 .. Max_Key) := (others => ' ');
   end record;

   type Slot_Record is record
      Used   : Boolean := False;
      Key    : Key_String;
      Kind   : Value_Kind := Kind_Raw;
      Length : Natural := 0;
      CRC    : Unsigned_32 := 0;
      Status : Slot_Status := Uninitialized;
   end record;

end toolkit.novram;
