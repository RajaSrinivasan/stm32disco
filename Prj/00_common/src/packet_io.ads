with System.Storage_Elements; use System.Storage_Elements;

with Serial_IO_Errors;
use Serial_IO_Errors;

--  Shared packet framing for the microcontroller and the host.
--
--  Toolkit.Packets and pkts are thin renames of this package, so both sides
--  compile the same implementation. LENGTH counts the payload plus the
--  trailing checksum byte. A completed receive is marked Received or
--  ChecksumError; a checksum failure stays visible on Status and is not
--  unpacked as a valid payload.
--
--  UART error bits live on the packet so the board driver can keep recording
--  them. Host-only debug printing stays out of this package.

package Packet_IO
  with SPARK_Mode => On
is

   -- codemd: begin segment=msgspec caption="Specification for messages"
   -- Application message types should be chosen not to clash with
   -- standard message types - identified as #8x#
   subtype Message_Type is Storage_Element;

   msg_Temp     : constant Message_Type := 16#11# ;
   msg_Light    : constant Message_Type := 16#21# ;
   msg_LightTs  : constant Message_Type := 16#22# ;
   msg_Weather  : constant Message_Type := 16#31# ;

   Msg_Sync     : constant Message_Type := 16#80# ;
   Msg_DateTime : constant Message_Type := 16#81# ;

   subtype Special_Bytes is Storage_Element;
   packet_begin  : constant Special_Bytes := 16#55#;
   packet_escape : constant Special_Bytes := 16#aa#; -- future
   packet_end    : constant Special_Bytes := 16#00#;    -- future

   -- Payload is nanoprotobuf encoded payload.
   -- Checksum follows the Payload

   -- +-------------+
   -- |     #55#    |     <- Implicitly transmitted
   -- |    MTYPE    |
   -- |   LENGTH    |     <- Payload plus the trailing checksum byte
   -- |   PAYLOAD   |
   -- |     ..      |
   -- |     ..      |
   -- |   CHECKSUM  |
   -- +-------------+
   -- codemd: end

   TYPE_IDX    : constant Storage_Offset := 1;
   LEN_IDX     : constant Storage_Offset := 2;
   PAYLOAD_IDX : constant Storage_Offset := 3;

   subtype Status_Type is Storage_Element;
   Buffer_Empty : constant Status_Type := 16#01#;
   Transmitting : constant Status_Type := 16#10#;
   Transmitted  : constant Status_Type := 16#11#;

   Receiving     : constant Status_Type := 16#20#;
   Received      : constant Status_Type := 16#21#;
   ChecksumError : constant Status_Type := 16#22#;

   MAX_SIZE : constant := 128;

   --  Bytes a packet occupies in Storage on top of its payload: MTYPE,
   --  LENGTH and the trailing CHECKSUM. The leading packet_begin byte is
   --  transmitted but never stored, so it does not count here.
   OVERHEAD : constant := 3;

   --  Largest payload that still leaves room for OVERHEAD in Storage.
   MAX_PAYLOAD : constant := MAX_SIZE - OVERHEAD;

   --  LENGTH on the wire is payload plus the checksum byte.
   MAX_WIRE_LENGTH : constant := MAX_PAYLOAD + 1;

   --  Constraining the cursors to the extent of Storage is what makes the
   --  indexed accesses provably in range: every assignment to Stored or
   --  Next_Out then carries a range check that GNATprove must discharge at
   --  the point where the cursor is advanced.
   subtype Buffer_Index is Storage_Offset range 1 .. MAX_SIZE;
   subtype Buffer_Count is Storage_Count range 0 .. MAX_SIZE;

   --  Next_Out legitimately runs one past the last stored byte once the
   --  packet has been fully handed out, hence the extra value.
   subtype Buffer_Cursor is Storage_Count range 0 .. MAX_SIZE + 1;

   type Packet is private;

   function Length (This : Packet) return Natural
   with Post => Length'Result <= MAX_SIZE, Inline;

   --  IDX is one-based. The old contract admitted IDX = 0, which indexed one
   --  slot below Storage'First.
   function Content (This : Packet; IDX : Natural) return Storage_Element
   with Pre => IDX in 1 .. Length (This), Inline;

   function State (This : Packet) return Status_Type
   with Inline;

   function Status (This : Packet) return Status_Type
   with Inline;

   --  Payload bytes only: LENGTH minus the trailing checksum. Zero when the
   --  header is not yet present or LENGTH is not a legal wire length.
   function Payload_Length (This : Packet) return Natural
   with Post => Payload_Length'Result <= MAX_PAYLOAD, Inline;

   procedure Set_Status (This : in out Packet; To : Status_Type)
   with
     Post => State (This) = To and Length (This) = Length (This)'Old,
     Inline;

   procedure SetStatus (This : in out Packet; To : Status_Type)
   with
     Post => Status (This) = To and Length (This) = Length (This)'Old,
     Inline;

   --  "out", not "in out": Clear overwrites every component, so the incoming
   --  value is never read.
   procedure Clear (This : out Packet)
   with Post => Length (This) = 0 and State (This) = Buffer_Empty, Inline;

   --  Copies Storage, cursors, receive status, sync, and UART error bits.
   --  Status is preserved so a ChecksumError remains detectable after the
   --  hand-off from the receiver.
   procedure Set (This : in out Packet; To : Packet)
   with Post => Length (This) = Length (To) and State (This) = State (To);

   --  MAX_PAYLOAD, not MAX_SIZE: the old precondition let a 128-byte payload
   --  through, and the framing bytes then ran off the end of Storage.
   procedure Set
     (This : in out Packet; To : Storage_Array; Mtype : Message_Type)
   with
     Pre => To'Length <= MAX_PAYLOAD,
     Post => Length (This) = To'Length + OVERHEAD
       and State (This) = Transmitting;

   --  A byte is dropped rather than stored when the packet is not yet
   --  synchronised on packet_begin, when it is already complete, or when
   --  Storage is full; hence the conditional postcondition.
   procedure Append (This : in out Packet; Value : Storage_Element)
   with
     Post =>
       (declare
          Was : constant Natural := Length (This)'Old;
        begin
          Length (This) in Was .. Was + 1
          and then (if Length (This) = Was + 1
                    then Content (This, Length (This)) = Value)),
     Inline;

   procedure GetNextOut
     (This     : in out Packet;
      Next_Out : out Storage_Element;
      Empty    : out Boolean);

   --  Stated through To's bounds rather than To'Length. Storage_Offset is a
   --  signed whole-address-range type, so for an arbitrary Storage_Array both
   --  To'Length and To'First + Length (This) can overflow it; the first two
   --  conjuncts rule that out, and the third is the actual capacity
   --  requirement. Any real destination array satisfies all three.
   procedure Get
     (This   : in out Packet;
      To     : in out Storage_Array;
      Stored : out Natural;
      Empty  : out Boolean)
   with
     Pre =>
       To'First >= 1
       and then To'First <= Storage_Offset'Last - Storage_Offset (MAX_SIZE)
       and then To'Last >= To'First + Storage_Offset (Length (This)) - 1,
     Post => Length (This) = 0 and Stored <= MAX_SIZE,
     Inline;

   --  Unpacks type and payload from a Received packet. LENGTH on the wire
   --  includes the checksum, so payloadlen is LENGTH - 1. A ChecksumError
   --  packet yields payloadlen = 0 and is cleared without copying payload.
   procedure Retrieve
     (This       : in out Packet;
      payload    : in out Storage_Array;
      payloadlen : out Storage_Count;
      mtype      : out Message_Type)
   with
     Pre =>
       payload'First = 1
       and then payload'Last >= Storage_Offset (MAX_PAYLOAD),
     Post =>
       Length (This) = 0
       and payloadlen <= Storage_Count (MAX_PAYLOAD);

   function PacketComplete (This : Packet) return Boolean
   with Inline;

   procedure Note_Error (This : in out Packet; Condition : Error_Conditions)
   with Inline;

   function Errors_Detected (This : Packet) return Error_Conditions
   with Inline;

   procedure Clear_Errors (This : in out Packet)
   with Inline;

   function Has_Error
     (This : Packet; Condition : Error_Conditions) return Boolean
   with Inline;

private
   -- codemd: begin segment=bufdef caption="Message Buffer (packet) Definition"
   type Packet is record
      Status       : Status_Type := Buffer_Empty;
      Storage      : Storage_Array (Buffer_Index) := (others => 0);
      Stored       : Buffer_Count := 0;
      Next_Out     : Buffer_Cursor := 0;
      --  Set once the sender's packet_begin marker has been seen. The old
      --  code overloaded Next_In for this and could never leave the
      --  unsynchronised state, so no incoming byte was ever stored.
      Synced       : Boolean := False;
      Error_Status : Error_Conditions := No_Error_Detected;
   end record;

   function Length (This : Packet) return Natural
   is (Natural (This.Stored));

   function State (This : Packet) return Status_Type
   is (This.Status);

   function Status (This : Packet) return Status_Type
   is (This.Status);

   function Content (This : Packet; IDX : Natural) return Storage_Element
   is (This.Storage (Storage_Offset (IDX)));

   function Payload_Length (This : Packet) return Natural
   is (if This.Stored >= Buffer_Count (LEN_IDX)
         and then Natural (This.Storage (LEN_IDX)) in 1 .. MAX_WIRE_LENGTH
       then Natural (This.Storage (LEN_IDX)) - 1
       else 0);

   --  Sum of Storage (1 .. Upto), the running checksum over a prefix of the
   --  packet. Taking the extent as a parameter lets VerifyChecksum recompute
   --  over the packet minus its trailing checksum byte without having to
   --  mutate the packet, which a SPARK function may not do.
   function CalcChecksum
     (This : Packet; Upto : Buffer_Count) return Storage_Element;

   --  Appends the checksum byte and accounts for it in LEN_IDX.
   procedure CalcChecksum (This : in out Packet)
   with
     Pre => Length (This) in Integer (PAYLOAD_IDX) - 1 .. MAX_SIZE - 1,
     Post => Length (This) = Length (This)'Old + 1;

   function VerifyChecksum (This : Packet) return Boolean
   with Pre => Length (This) >= 1;

   -- codemd: end
end Packet_IO;
