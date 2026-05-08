

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces ; use Interfaces ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;

with Serial_IO;                    use Serial_IO;

package toolkit.blog is
   pragma Elaborate_Body ;

   MAX_PACKET_SIZE : constant := 100 ;
   MSG_OVERHEAD : constant := 8 ;
   MAX_PAYLOAD_SIZE : constant := MAX_PACKET_SIZE - MSG_OVERHEAD ;

   type Message is tagged limited private;
   function Length (This : Message) return Unsigned_8 with Inline;
   procedure Clear (This : in out Message) with
     Post => Length (This) = 0 ,
     Inline;
   procedure Transmit( This : in out Message ;
                       Payload : Storage_Array ;
                       Mtype : Unsigned_8 := 0) with
            Pre => Payload'Length <= MAX_PAYLOAD_SIZE ;

   procedure Receive( This : in out Message );
   procedure Get( This : in out Message ;
                  Payload : out Storage_Array ;
                  Mtype : out Unsigned_8 ;
                  Payload_length : out Storage_Offset ) with
            Pre => Payload'Length >= MAX_PAYLOAD_SIZE ;

   procedure Await_Transmission_Complete (This : in out Message) with Inline;
   --  Used for non-blocking output, to wait until the last char has been sent.

   procedure Await_Reception_Complete (This : in out Message) with Inline;
   --  Used for non-blocking input, to wait until the last char has been
   --  received (end of message recognized)

   subtype Message_Type is Unsigned_8 ;
   Msg_Text : constant Message_Type      := 16#00# ;
   Msg_Start : constant Message_Type     := 16#80# ;
   Msg_DateTime : constant Message_Type  := 16#81# ;
   
   Msg_Malformed : constant Message_Type := 16#fe# ;
   Msg_BufOvfl : constant  Message_Type  := 16#ff# ;
private
   packet_begin : constant Unsigned_8 := 16#55#;
   packet_end   : constant Unsigned_8 := 16#AA#;

   Overhead : constant Storage_Offset := 1       -- beg
                        + 1       -- payload length
                        + 1       -- packet type
                        + 4 ;     -- crc

   BEG_IDX : constant := 1 ;
   LEN_IDX : constant := 2;
   TYPE_IDX : constant := 3;
   PAYLOAD_IDX : constant := 4 ;

   type Message is tagged limited record
      Data : Storage_Array (1 .. MAX_PACKET_SIZE ) ;
      Next_Idx : Integer := 1 ;
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;
   end record;


end toolkit.blog ;