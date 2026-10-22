with Ada.Sequential_IO ;
with System.Storage_Elements ; use System.Storage_Elements ;
with pkts ;
package services is
   package Byte_IO is new Ada.Sequential_IO (System.Storage_Elements.Storage_Element);
   procedure Set_Device( devspec : String ) ;
   protected InPacket is
      Entry Get( inp : in out pkts.Packet );
      procedure Init ;
      procedure Gotc( c : Storage_Element );
   private
      inpkt : pkts.Packet ;
      message_received : boolean := false ;
   end InPacket ;

   protected OutPacket is
      Entry Send( outp : in out pkts.Packet );
      procedure Init  ;
   private
      outpkt : pkts.Packet ;
      send_in_progress : boolean := false ;
   end OutPacket ;



   task Receiver is
      Entry StartReceiving ;
   end Receiver ;
  
end services ;
