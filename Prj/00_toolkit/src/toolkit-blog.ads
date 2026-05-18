

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces ; use Interfaces ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;



package toolkit.blog is
   pragma Elaborate_Body ;

   MAX_PACKET_SIZE : constant := 100 ;
   MSG_OVERHEAD : constant := 8 ;
   MAX_PAYLOAD_SIZE : constant := MAX_PACKET_SIZE - MSG_OVERHEAD ;

   type BinaryMessage is abstract tagged limited private;
   function Length (This : BinaryMessage'Class) return Storage_Offset with Inline;
   procedure Clear (This : in out BinaryMessage'Class) with
     Post => Length (This) = 0 ,
     Inline;
   procedure Transmit( This : in out BinaryMessage ;
                       Payload : Storage_Array ;
                       Mtype : Storage_Element := 0) is abstract ;

   procedure Setup( This : in out BinaryMessage'Class ;
                     Payload : Storage_Array ; 
                     Mtype : Storage_Element ) ;
   procedure Next(This : in out BinaryMessage'Class ;
                  tosend : out Storage_Element ;
                  done : out boolean );

   procedure Receive( This : in out BinaryMessage ) is abstract ;

   procedure Received( This : in out BinaryMessage'Class ;
                       input : Storage_Element ;
                       done : out boolean ) ;

   procedure Get( This : in out BinaryMessage'Class ;
                  Payload : out Storage_Array ;
                  Mtype : out Storage_Element ;
                  Payload_length : out Storage_Offset ) with
            Pre => Payload'Length >= MAX_PAYLOAD_SIZE ;

   subtype Message_Type is Storage_ELement ;
   Msg_Text : constant Message_Type      := 16#00# ;
   Msg_Start : constant Message_Type     := 16#80# ;
   Msg_DateTime : constant Message_Type  := 16#81# ;
   
   Msg_Malformed : constant Message_Type := 16#fe# ;
   Msg_BufOvfl : constant  Message_Type  := 16#ff# ;
private
   packet_begin : constant Message_Type := 16#55#;
   packet_end   : constant Message_Type := 16#AA#;

   Overhead : constant Storage_Offset := 1       -- beg
                        + 1       -- payload length
                        + 1       -- packet type
                        + 1 ;     -- checksum

   BEG_IDX : constant := 1 ;
   LEN_IDX : constant := 2;
   TYPE_IDX : constant := 3;
   PAYLOAD_IDX : constant := 4 ;

   type BinaryMessage is abstract tagged limited
   record
      Data : Storage_Array (1 .. MAX_PACKET_SIZE ) ;
      Next_Idx : Storage_Offset := 1 ;
   end record;


end toolkit.blog ;