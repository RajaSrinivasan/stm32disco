with System.Storage_Elements;      use System.Storage_Elements;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;

with Serial_IO; use Serial_IO;

with Toolkit.Packets;

--  A message buffer: a packet plus the two suspension objects that the
--  serial drivers signal on.
--
--  This package is deliberately outside SPARK. It is tagged, so its
--  primitives dispatch, and it holds suspension objects, which SPARK will not
--  accept as components of a non-synchronized record. Neither restriction can
--  be worked around without changing the interface its callers rely on.
--
--  All of the arithmetic that could actually fail at run time - framing,
--  cursors, payload copying, checksum - lives in Toolkit.Packets, which is in
--  SPARK and is proved. Everything below either forwards to it or touches a
--  suspension object. The contracts are repeated here so that they are still
--  checked at run time when assertions are enabled.
--
--  The organization is a result of refactoring using AI tools. Hence the duplication of
--  some names
package toolkit.messages is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;

   --  The wire format is defined in Toolkit.Packets and re-exported unchanged
   --  so that existing "toolkit.messages.TYPE_IDX" style references keep
   --  working.
   subtype Message_Type is Storage_Element ;

   -- Msg_Sync     : constant Message_Type := Toolkit.Packets.Msg_Sync;
   --   Msg_DateTime : constant Message_Type := Toolkit.Packets.Msg_DateTime;

   subtype Special_Bytes is Toolkit.Packets.Special_Bytes;
   packet_begin  : constant Special_Bytes := Toolkit.Packets.packet_begin;
   packet_escape : constant Special_Bytes := Toolkit.Packets.packet_escape;
   packet_end    : constant Special_Bytes := Toolkit.Packets.packet_end;

   TYPE_IDX    : constant Storage_Offset := Toolkit.Packets.TYPE_IDX;
   LEN_IDX     : constant Storage_Offset := Toolkit.Packets.LEN_IDX;
   PAYLOAD_IDX : constant Storage_Offset := Toolkit.Packets.PAYLOAD_IDX;

   subtype Status_Type is Toolkit.Packets.Status_Type;
   Buffer_Empty : constant Status_Type := Toolkit.Packets.Buffer_Empty;
   Transmitting : constant Status_Type := Toolkit.Packets.Transmitting;
   Transmitted  : constant Status_Type := Toolkit.Packets.Transmitted;

   Receiving     : constant Status_Type := Toolkit.Packets.Receiving;
   Received      : constant Status_Type := Toolkit.Packets.Received;
   ChecksumError : constant Status_Type := Toolkit.Packets.ChecksumError;

   MAX_SIZE : constant := Toolkit.Packets.MAX_SIZE;
   OVERHEAD : constant := Toolkit.Packets.OVERHEAD;
   MAX_PAYLOAD : constant := Toolkit.Packets.MAX_PAYLOAD;

   type Buffer is tagged limited private;
   type BufferPtr is access all Buffer;

   type Message_Processor is access
        procedure ( msg : BufferPtr ) ;
        
   function Length (This : Buffer) return Natural
   with Post => Length'Result <= MAX_SIZE, Inline;

   function Content (This : Buffer; IDX : Natural) return Storage_Element
   with Pre => IDX in 1 .. Length (This), Inline;

   procedure Clear (This : in out Buffer)
   with Post => Length (This) = 0 and State (This) = Buffer_Empty, Inline;

   function State (This : Buffer) return Status_Type
   with Inline;

   function Status (This : Buffer) return Status_Type
   with Inline;

   function Payload_Length (This : Buffer) return Natural
   with Post => Payload_Length'Result <= MAX_PAYLOAD, Inline;

   procedure Set (This : in out Buffer; To : Buffer)
   with Post => Length (This) = Length (To);

   procedure Set
     (This : in out Buffer; To : Storage_Array; Mtype : Message_Type)
   with
     Pre => To'Length <= MAX_PAYLOAD,
     Post => Length (This) = To'Length + OVERHEAD;

   procedure Set
     (This  : in out Buffer;
      To    : System.Address;
      ToLen : Natural;
      Mtype : Message_Type)
   with Pre => ToLen <= MAX_PAYLOAD, Post => Length (This) = toLen + OVERHEAD;

   procedure Append (This : in out Buffer; Value : Storage_Element)
   with Inline;

   procedure GetNextOut
     (This     : in out Buffer;
      Next_Out : out Storage_Element;
      Empty    : out Boolean);
   procedure Get
     (This     : in out Buffer;
      Next_Out : out Storage_Element;
      Empty    : out Boolean);
   procedure Get
     (This   : in out Buffer;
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

   procedure Retrieve
     (This       : in out Buffer;
      payload    : in out Storage_Array;
      payloadlen : out Storage_Count;
      mtype      : out Message_Type)
   with
     Pre =>
       payload'First = 1
       and then payload'Last >= Storage_Offset (MAX_PAYLOAD),
     Post => Length (This) = 0 and payloadlen <= Storage_Count (MAX_PAYLOAD);

   function PacketComplete (This : Buffer) return Boolean
   with inline;
   procedure Await_Transmission_Complete (This : in out Buffer)
   with Inline;
   procedure Await_Reception_Complete (This : in out Buffer)
   with Inline;
   procedure Signal_Transmission_Complete (This : in out Buffer)
   with Inline;
   procedure Signal_Reception_Complete (This : in out Buffer)
   with Inline;
   procedure Note_Error (This : in out Buffer; Condition : Error_Conditions)
   with Inline;
   function Errors_Detected (This : Buffer) return Error_Conditions
   with Inline;

   procedure Clear_Errors (This : in out Buffer)
   with Inline;
   function Has_Error
     (This : Buffer; Condition : Error_Conditions) return Boolean
   with Inline;
   procedure Set_Status (This : in out Buffer; to : Status_Type)
   with inline;
   function Buffer_Status (This : Buffer) return Status_Type
   with inline;

private

   type Buffer is tagged limited record
      Data                  : Toolkit.Packets.Packet;
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
   end record;

end toolkit.messages;
