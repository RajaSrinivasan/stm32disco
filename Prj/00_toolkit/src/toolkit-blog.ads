

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces ; use Interfaces ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;



package toolkit.blog is
   pragma Elaborate_Body ;

   MAX_PACKET_SIZE : constant := 100 ;
   MSG_OVERHEAD : constant := 8 ;
   MAX_PAYLOAD_SIZE : constant := MAX_PACKET_SIZE - MSG_OVERHEAD ;

   type Message is abstract tagged limited private;
   function Length (This : Message'Class) return Unsigned_8 with Inline;
   procedure Clear (This : in out Message'Class) with
     Post => Length (This) = 0 ,
     Inline;
   procedure Transmit( This : in out Message ;
                       Payload : Storage_Array ;
                       Mtype : Unsigned_8 := 0) is abstract ;

   procedure Setup( This : in out Message'Class ;
                     Payload : Storage_Array ; 
                     Mtype : Unsigned_8 ) ;
   procedure Next(This : in out Message'Class ;
                  tosend : out Storage_Element ;
                  done : out boolean );

   procedure Receive( This : in out Message ) is abstract ;

   procedure Received( This : in out Message'Class ;
                       input : Storage_Element ;
                       done : out boolean ) ;

   procedure Get( This : in out Message'Class ;
                  Payload : out Storage_Array ;
                  Mtype : out Unsigned_8 ;
                  Payload_length : out Storage_Offset ) with
            Pre => Payload'Length >= MAX_PAYLOAD_SIZE ;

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

   type Message is abstract tagged limited
   record
      Data : Storage_Array (1 .. MAX_PACKET_SIZE ) ;
      Next_Idx : Integer := 1 ;

   end record;


end toolkit.blog ;