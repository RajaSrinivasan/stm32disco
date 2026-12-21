------------------------------------------------------------------------------
--  Non-volatile store for STM32F407VG. Application values live in SRAM
--  (the RAM shadow). Persistence is a CRC-protected snapshot in the top of
--  internal Flash. Declare variables with Novram.Variable.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;
with System;

package Novram is
   pragma SPARK_Mode (Off);

   Max_Slots     : constant := 16;
   Max_Key       : constant := 16;
   Max_Payload   : constant := 32;

   type Slot_Id is range 0 .. Max_Slots;

   type Slot_Status is
     (Uninitialized,
      Restored,       --  CRC matched, value loaded from Flash
      Defaulted,      --  first boot, missing record, or CRC mismatch
      CRC_Error,      --  last read found a bad CRC (value is the default)
      Persist_Failed);

   type Value_Kind is (Kind_Raw, Kind_Float, Kind_U32, Kind_I32, Kind_Bool);

   --  Called automatically on the first use if the application has not
   --  already called it. Loads every registered variable from Flash.
   procedure Initialize;

   function Initialized return Boolean;
   function Active_Bank return Unsigned_32;
   function Sequence return Unsigned_32;
   function First_Boot return Boolean;
   function Registered_Count return Natural;

   function Status_Of (Slot : Slot_Id) return Slot_Status;
   function Kind_Of (Slot : Slot_Id) return Value_Kind;
   function Key_Of (Slot : Slot_Id) return String;
   function CRC_Of (Slot : Slot_Id) return Unsigned_32;
   function Payload_Length (Slot : Slot_Id) return Natural;

   --  Verify the Flash CRC and refresh the RAM shadow. On mismatch or a
   --  missing record the declared default is restored.
   procedure Recall
     (Slot    : Slot_Id;
      Dest    : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status);

   --  Update the RAM shadow, compute a new CRC, and commit a ping-pong
   --  snapshot to the inactive Flash bank.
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
     (Key           : String;
      Kind          : Value_Kind;
      Default_Addr  : System.Address;
      Shadow_Addr   : System.Address;
      Length        : Natural;
      Slot          : out Slot_Id);

private

   type Key_String is record
      Length : Natural := 0;
      Text   : String (1 .. Max_Key) := (others => ' ');
   end record;

   type Slot_Record is record
      Used         : Boolean := False;
      Key          : Key_String;
      Kind         : Value_Kind := Kind_Raw;
      Length       : Natural := 0;
      Default_Addr : System.Address := System.Null_Address;
      Shadow_Addr  : System.Address := System.Null_Address;
      CRC          : Unsigned_32 := 0;
      Status       : Slot_Status := Uninitialized;
   end record;

end Novram;
