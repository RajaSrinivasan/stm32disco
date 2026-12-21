------------------------------------------------------------------------------
--  Non-volatile store for STM32F407VG.
--
--  Values live in SRAM. Flash sectors 10-11 hold a versioned database
--  image: a header (name, when created, slot counts, contents CRC) and one
--  CRC-protected record per variable. A record may be a scalar or any
--  definite composite, including an Ada record.
--
--  Declare holders with Novram.Slots (one instantiation per type), not one
--  package per variable.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System;

package Novram is
   pragma SPARK_Mode (Off);

   Max_Slots   : constant := 16;
   Max_Key     : constant := 16;
   Max_Payload : constant := 64;

   --  Bump this when the on-Flash layout changes. A stored image with a
   --  different version is erased and rebuilt from defaults.
   Design_Version : constant Unsigned_16 := 1;

   --  Reserved. Version 1 stores plaintext. A set bit means a future image
   --  this firmware cannot read; the bank is wiped rather than decoded.
   Flag_Encrypted : constant Unsigned_16 := 2#0000_0000_0000_0001#;

   type Slot_Id is range 0 .. Max_Slots;

   type Slot_Status is
     (Uninitialized,
      Restored,
      Defaulted,
      CRC_Error,
      Persist_Failed);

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
   end record;

   --  Name is the database identity stored in the header. A stored image
   --  with another name or another Design_Version is wiped.
   procedure Initialize (Name : String := "disco");

   function Initialized return Boolean;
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
   procedure Restore_Defaults;
   procedure Corrupt (Slot : Slot_Id; Outcome : out Flash_Status);

   function Find (Key : String) return Slot_Id;

   procedure Register
     (Key          : String;
      Kind         : Value_Kind;
      Default_Addr : System.Address;
      Length       : Natural;
      Slot         : out Slot_Id);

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

end Novram;
