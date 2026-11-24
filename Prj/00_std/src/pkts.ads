with System.Storage_Elements; use System.Storage_Elements;

-- Initial implementation of the messaging and packet data structure 
--  for a supervisory environment like Linux.
-- Ideally and theoretically this should be the same as
-- the toolkit.packets package. However the library organization,
-- the debug environment and the toolset to build lead to a replication 
-- in the short term.

-- Messages and thus packets originate and terminate on either system -
-- the embedded or supervisory.
package pkts
  with SPARK_Mode => On
is
   Debug : boolean := false ;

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

   OVERHEAD : constant := 3;

   --  Largest payload that still leaves room for OVERHEAD in Storage.
   MAX_PAYLOAD : constant := MAX_SIZE - OVERHEAD;


   subtype Buffer_Index is Storage_Offset range 1 .. MAX_SIZE;
   subtype Buffer_Count is Storage_Count range 0 .. MAX_SIZE;
   subtype Buffer_Cursor is Storage_Count range 0 .. MAX_SIZE + 1;

   type Packet is private;

   function Length (This : Packet) return Natural
   with Post => Length'Result <= MAX_SIZE, Inline;

   function Content (This : Packet; IDX : Natural) return Storage_Element
   with Pre => IDX in 1 .. Length (This), Inline;

   function Status (This : Packet) return Status_Type
   with Inline;

   procedure SetStatus (This : in out Packet; To : Status_Type)
   with
     Post => Status (This) = To and Length (This) = Length (This)'Old,
     Inline;

   procedure Clear (This : out Packet)
   with Post => Length (This) = 0 and Status (This) = Buffer_Empty, Inline;

   procedure Set (This : in out Packet; To : Packet)
   with Post => Length (This) = Length (To);


   procedure Set
     (This : in out Packet; To : Storage_Array; Mtype : Message_Type)
   with
     Pre => To'Length <= MAX_PAYLOAD,
     Post => Length (This) = To'Length + OVERHEAD;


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

   function CalcChecksum
     (This : Packet; Upto : Buffer_Count) return Storage_Element;

   function VerifyChecksum (This : Packet) return Boolean
   with Pre => Length (This) >= 1;

end pkts ;
