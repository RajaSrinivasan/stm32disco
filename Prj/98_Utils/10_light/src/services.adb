with Ada.Sequential_IO ;
package body services is
   protected body InPacket is
      Entry Get( inp : in out pkts.Packet ) when inpkt.Status = pkts.Received or inpkt.Status = pkts.ChecksumError is
      begin
         inp.Set(inpkt) ;
         pkts.Clear(inpkt);
      end Get ;
      Entry Gotc( c : Storage_Element ) when inpkt.Status /= pkts.Received is
      begin
         inpkt.Append( c );
      end Gotc ;
   end InPacket ;
   package Byte_IO is new Ada.Sequential_IO (System.Storage_Elements.Storage_Element);

   task body Receiver is
      ttybytesF : Byte_IO.File_Type;
      byte : System.Storage_Elements.Storage_Element ;
   begin
      accept StartReceiving( devicespec : String ) do
         Byte_IO.Open( ttybytesF , Byte_Io.In_File , devicespec );
         loop
            Byte_Io.Read( ttybytesF , byte );
            InPacket.Gotc(byte) ;
         end loop ;
      end StartReceiving ;
   end Receiver ;
end services ;