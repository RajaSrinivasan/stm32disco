with System.Storage_Elements ;
with Interfaces ; use Interfaces ;

package blog is

   type Message (Physical_Size : Unsigned_8) is tagged limited private;
   function Length (This : Message) return Unsigned_8 with Inline;
   procedure Clear (This : in out Message) with
     Post => Length (This) = 0 ,
     Inline;
   procedure Transmit( This : in out Message ;
                       Payload : System.Storage_Elements.Storage_Array ) ;
   procedure Receive( This : in out Message );
   procedure Get( This : in Message ;
                  Payload : System.Storage_Elements.Storage_Array ) ;

   procedure Await_Transmission_Complete (This : in out Message) with Inline;
   --  Used for non-blocking output, to wait until the last char has been sent.

   procedure Await_Reception_Complete (This : in out Message) with Inline;
   --  Used for non-blocking input, to wait until the last char has been
   --  received (end of message recognized)

private
   packet_begin : constant Unsigned_8 := 16#55#;
   packet_end   : constant Unsigned_8 := 16#AA#;

   Overhead : constant := 1       -- beg
                        + 1       -- payload length
                        + 1       -- packet type
                        + 4 ;     -- crc

   BEG_IDX : constant := 1 ;
   LEN_IDX : constant := 2;
   TYPE_IDX : constant := 3;

   type Message (Physical_Size : Unsigned_8) is tagged limited record
      Data : System.Storage_Elements.Storage_Array (1 .. Physical_Size + Overhead) ;

      Next_Idx : Integer := 1 ;

      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;
   end record;
end blog ;