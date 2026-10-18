with System.Storage_Elements ; use System.Storage_Elements ;
with pkts ;
package services is

   protected InPacket is

      Entry Get( inp : in out pkts.Packet );
      procedure Init ;
      procedure Gotc( c : Storage_Element );
   private
      inpkt : pkts.Packet ;
      message_received : boolean := false ;
   end InPacket ;

   task Receiver is
      Entry StartReceiving( devicespec : String ) ;
   end Receiver ;
end services ;
