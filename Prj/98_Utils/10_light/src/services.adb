with Ada.Sequential_IO ;
with Ada.Text_Io; use Ada.Text_Io;
with Interfaces ; use Interfaces ;

with hex ; use hex ;
package body services is
   protected body InPacket is
      Entry Get( inp : in out pkts.Packet ) when message_received is
      begin
         Put_Line("Retrieving");
         inp.Set(inpkt) ;
         inpkt.Clear ;
         message_received := false ;
      end Get ;
      procedure Init is
      begin
          inpkt.Clear ;
      end Init ;
      procedure Gotc( c : Storage_Element ) is
      begin
         inpkt.Append( c );
         -- Put( hex.Image( Unsigned_8(Inpkt.Status) )) ; Put(":") ; Flush ;
         if inpkt.Status = pkts.Received or inpkt.Status = pkts.ChecksumError
         then
            message_received := true ;
         end if ;
      end Gotc ;
   end InPacket ;
   package Byte_IO is new Ada.Sequential_IO (System.Storage_Elements.Storage_Element);

   task body Receiver is
      ttybytesF : Byte_IO.File_Type;
      byte : System.Storage_Elements.Storage_Element ;
   begin

      accept StartReceiving( devicespec : String ) do
         InPacket.Init ;
         Byte_IO.Open( ttybytesF , Byte_Io.In_File , devicespec );
      end StartReceiving ;

      Put_Line("Starting reception");
      loop
         Byte_Io.Read( ttybytesF , byte );
         InPacket.Gotc(byte) ;
      end loop ;

   end Receiver ;
end services ;