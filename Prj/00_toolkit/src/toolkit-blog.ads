

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces ; use Interfaces ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;

package toolkit.blog is
   pragma Elaborate_Body ;

   -- Protocol Overview:
   -- Controller:
   --  Initial State:
   --  Controller will send out a Sync_Payload at 1 Hz at the beginning
   --   When Controller receives a Msg_DateTime , it will stop sending these
   --   and transitions to Application Data State
   --  Application Data State:
   --   Start sending out an Application Data packets
   --   Once App Data packets are started, Controller will expect 
   --     to receive a Msg_DateTime every minute. Failure to receive this 
   --     for 3 minutes will cause the Controller to go back to 
   --     Initial State
   --   If the application requires other inputs like setpoints, these
   --      will serve as a heartbeat (instead of Msg_DateTime)

   -- Supervisory app:
   --   Initial State:
   --     Upon Startup, send Msg_DateTime to Controller. 
   --     Wait for a complete packet
   --     Start handling packets
   --   Message Processing:
   --     If no messages are received for 1 minute, go back to Initial State

   -- Anytime a message reception indicates an error,
   --   either hardware or checksum or others, go back to the Initial State
   
   -- Packet Structure:
   -- 1 byte begin byte (0x55)
   -- 1 byte packet type
   -- 1 byte payload length
   -- n bytes payload (n = payload length)
   -- 1 byte checksum (sum of all bytes mod 256) 
   --
   -- Payload is (nano)protobuf encoded. This enables host applications
   -- and the embedded controller to share the message structure.
   -- 
   -- Receiver waits for packet begin byte. Discards all other bytes.
   -- Then bytes are captured until payload length is received. 
   --  The payload length bytes are then captured, the last byte
   --  being the checksum.
   --  Checksum is verified. 
   --  If checksum is valid, the packet is considered complete. 
   --  If not, the packet is discarded and the receiver waits for 
   --  the next packet begin byte.

   MAX_PACKET_SIZE : constant := 100 ;
   MSG_OVERHEAD : constant Storage_Offset := 1       -- begin byte
                        + 1       -- packet type
                        + 1       -- payload length
                        + 1 ;     -- checksum
   MAX_PAYLOAD_SIZE : constant := MAX_PACKET_SIZE - MSG_OVERHEAD ;

   subtype Message_Type is Storage_Element ;
   Msg_Text : constant Message_Type      := 16#00# ;
   Msg_Binary : constant Message_Type    := 16#01# ;

   Msg_Sync : constant Message_Type      := 16#80# ;
   Msg_DateTime : constant Message_Type  := 16#81# ;
   
   subtype Special_Bytes is Storage_Element ;
   packet_begend : constant Special_Bytes := 16#55# ;

   type payload_type is array (integer range <>) of Storage_Element;

   Sync_Payload : constant payload_type :=  ( 16#17# , 16#01# , 16#22# , 16#07#) ;


   type Error_Conditions is mod 256;

   No_Error_Detected      : constant Error_Conditions := 2#0000_0000#;
   Parity_Error_Detected  : constant Error_Conditions := 2#0000_0001#;
   Noise_Error_Detected   : constant Error_Conditions := 2#0000_0010#;
   Frame_Error_Detected   : constant Error_Conditions := 2#0000_0100#;
   Overrun_Error_Detected : constant Error_Conditions := 2#0000_1000#;
   DMA_Error_Detected     : constant Error_Conditions := 2#0001_0000#;

   type BinaryMessage is abstract tagged limited private;
   function Length (This : BinaryMessage'Class) return Storage_Offset with Inline;
   procedure Clear (This : in out BinaryMessage'Class) with
     Post => Length (This) = 0 ,
     Inline;
   procedure Note_Error (This : in out  BinaryMessage'Class; Condition : Error_Conditions)
   with Inline;



private

   BEG_IDX : constant := 1 ;
   TYPE_IDX : constant := 3;
   LEN_IDX : constant := 3;
   PAYLOAD_IDX : constant := 4 ;
   -- Checksum is last byte of packet, so it is at index LEN_IDX + 
   --   payload length (content at LEN_IDX))
   type BinaryMessage is abstract tagged limited
   record
      Data : Storage_Array (1 .. MAX_PACKET_SIZE ) ;
      Next_Idx : Storage_Offset := 0 ;
      Error_Status          : Error_Conditions := No_Error_Detected;
   end record;

   procedure Next(This : in out BinaryMessage'Class ;
                  tosend : out Storage_Element ;
                  done : out boolean );

   procedure Received( This : in out BinaryMessage'Class ;
                       input : Storage_Element ;
                       done : out boolean ) ;

   -- In the following, payload is nanoprotobuf encoded. Mtype is used to decode
   -- CRC or checksum is added by this layer and stripped off before returning
   -- the payload.

   procedure Setup( This : in out BinaryMessage'Class ;
                   Payload : Storage_Array ; 
                   Mtype : Storage_Element ) with
                   Pre => Payload'Length <= MAX_PAYLOAD_SIZE and
                   This.Next_Idx = 1 ;

  -- The payload is NanoProtobuf encoded. So the receiver needs to decode
   -- based on Mtype.
   -- Checksum (or CRC) is already verified and will be stripped before
   -- returning.
   procedure Get( This : in out BinaryMessage'Class ;
                  Payload : out Storage_Array ;
                  Mtype : out Storage_Element ;
                  Payload_length : out Storage_Offset ) with
                  Pre => Payload'Length >= MAX_PAYLOAD_SIZE ; 
end toolkit.blog ;