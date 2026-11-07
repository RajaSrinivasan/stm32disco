with Ada.Sequential_IO ;
with Ada.Streams ; 
with Ada.Text_Io; use Ada.Text_Io;
with Interfaces ; use Interfaces ;

with Ada.Synchronous_Task_Control ; use Ada.Synchronous_Task_Control ;
with GNAT.Serial_Communications;

with hex ; use hex ;
package body services is

   -- codemd: begin segment=iodevsup caption="Access to the port on the supervisory system"
   ttybytesF : GNAT.Serial_Communications.Serial_Port ;

   procedure Set_Device( devspec : String ) is
   begin
      GNAT.Serial_Communications.Open( ttybytesF , GNAT.Serial_Communications.Port_Name(devspec) );
   end Set_Device ;
   -- codemd: end

   -- codemd: begin segment=inpktsup caption="Packet reception"
   protected body InPacket is

      procedure Init is
      begin
         inpkt.Clear ;
         message_received := false ;
      end Init ;
      -- Byte handling - detecting packet boundaries and allow
      -- the client to retrieve the packet.   
      procedure Gotc( c : Storage_Element ) is
      begin
         inpkt.Append( c );
         if inpkt.Status = pkts.Received or inpkt.Status = pkts.ChecksumError
         then
            message_received := true ;
         end if ;
      end Gotc ;
      -- the caller waits till the message is received
      Entry Get( inp : in out pkts.Packet ) when message_received is
      begin
         pragma Debug(Put_Line("Retrieving")) ;
         inp.Set(inpkt) ;
         inpkt.Clear ;
         message_received := false ;
      end Get ;

   end InPacket ;
   -- codemd: end

   protected body OutPacket is
      Entry Send( outp : in out pkts.Packet ) when not send_in_progress is
         nxtc : Storage_Element ;
         outbytes : Ada.Streams.Stream_Element_Array(1..1) ;
         endofpkt : boolean ;
      begin
         Put_Line("Sending a packet");
         outpkt.Set(outp) ;
         outp.Clear ;
         send_in_progress := true ;
         loop
            outpkt.GetNextOut( nxtc , endofpkt );
            if endofpkt
            then
               send_in_progress := false ;
               outpkt.Clear ;
               return ;
            end if ;
            outbytes(1) := Ada.Streams.Stream_Element(nxtc) ;
            GNAT.Serial_Communications.Write( ttybytesF , outbytes );
         end loop ;
      end Send;

      procedure Init is
      begin
         outpkt.Clear ;
         send_in_progress := false ;
      end Init ;

   end OutPacket ;

   task body Receiver is
      byte : System.Storage_Elements.Storage_Element ;
      buffer : Ada.Streams.Stream_Element_Array(1..1) ;
      NumBytes : Ada.Streams.Stream_Element_Offset ;
   begin
         accept StartReceiving do
            InPacket.Init ;
         end StartReceiving ;
         Put_Line("Starting reception");
         loop
            GNAT.Serial_Communications.Read( ttybytesF , buffer , NumBytes );
            InPacket.Gotc(Storage_Element(buffer(1))) ;
         end loop ;
   end Receiver;

end services ;