with System.Storage_Elements; use System.Storage_Elements;

--  The wire format and all of the buffer arithmetic behind Toolkit.Messages.
--
--  This is the half of a message buffer that is pure data: framing, cursors,
--  payload copying and the checksum. It is proved free of run-time errors.
--
--  The suspension objects that a Buffer also carries had to stay out: SPARK
--  rejects a synchronized component inside a non-synchronized record, and
--  that rule is not one a private view can hide. Toolkit.Messages therefore
--  keeps the tagged Buffer, owns the two suspension objects, and delegates
--  every data operation here. Its public interface is unchanged.

package pkts
  with SPARK_Mode => On
is
   Debug : boolean := false ;
   -- codemd: begin segment=msgspec caption="Specification for messages"
   -- Application message types should be chosen not to clash with
   -- standard message types - identified as #8x#
   subtype Message_Type is Storage_Element;

   msg_Temp     : constant Message_Type := 16#11# ;
   msg_Light    : constant Message_Type := 16#21# ;
   msg_LightTs  : constant Message_Type := 16#22# ;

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
   Buffer_Set : constant Status_Type   := 16#02# ;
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

   function Status (This : Packet) return Status_Type
   with Inline;

   procedure SetStatus (This : in out Packet; To : Status_Type)
   with
     Post => Status (This) = To and Length (This) = Length (This)'Old,
     Inline;

   --  "out", not "in out": Clear overwrites every component, so the incoming
   --  value is never read.
   procedure Clear (This : out Packet)
   with Post => Length (This) = 0 and Status (This) = Buffer_Empty, Inline;

   procedure Set (This : in out Packet; To : Packet)
   with Post => Length (This) = Length (To);

   --  MAX_PAYLOAD, not MAX_SIZE: the old precondition let a 128-byte payload
   --  through, and the framing bytes then ran off the end of Storage.
   procedure Set
     (This : in out Packet; To : Storage_Array; Mtype : Message_Type)
   with
     Pre => To'Length <= MAX_PAYLOAD,
     Post => Length (This) = To'Length + OVERHEAD;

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

   -- Payload retrieval.
   --   
   procedure Retrieve
     (This   : in out Packet;
      payload     : in out Storage_Array;
      payloadlen : out System.Storage_Elements.Storage_Count ;
      mtype : out System.Storage_Elements.Storage_Element )
   with
     Pre => payload'First = 1 , 
     Post => payloadlen <= MAX_SIZE and then Length (This) = 0 ,
     Inline;

   function PacketComplete (This : Packet) return Boolean
   with Inline;

private
   -- codemd: begin segment=bufdef caption="Message Buffer Definition"
   type Packet is record
      Status       : Status_Type := Buffer_Empty;
      Storage      : Storage_Array (Buffer_Index) := (others => 0);
      Stored       : Buffer_Count := 0;
      Next_Out     : Buffer_Cursor := 0;
   end record;

   function Length (This : Packet) return Natural
   is (Natural (This.Stored));

   function Status (This : Packet) return Status_Type
   is (This.Status);

   function Content (This : Packet; IDX : Natural) return Storage_Element
   is (This.Storage (Storage_Offset (IDX)));

   --  Sum of Storage (1 .. Upto), the running checksum over a prefix of the
   --  packet. Taking the extent as a parameter lets VerifyChecksum recompute
   --  over the packet minus its trailing checksum byte without having to
   --  mutate the packet, which a SPARK function may not do.
   function CalcChecksum
     (This : Packet; Upto : Buffer_Count) return Storage_Element;

   function VerifyChecksum (This : Packet) return Boolean
   with Pre => Length (This) >= 1;

   -- codemd: end
end pkts ;
