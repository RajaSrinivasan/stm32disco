with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_Io; use Ada.Text_Io ;
with Ada.Float_Text_IO ; use Ada.Float_Text_IO ;
--with Ada.Integer_Text_Io; use Ada.Integer_Text_IO ;
with hex ; use hex ;
with Ada.Sequential_IO;

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces; use Interfaces;
with Interfaces.C ; use Interfaces.C;
with getset ;
with services ;
with pkts ;

procedure LeanLight is
   tty : constant String := Ada.Command_Line.Argument(1);

   buffer : array( 1..128 ) of System.Storage_Elements.Storage_Element ;
   pktlen : Integer ;

   mypkt : pkts.Packet ;

begin
   services.Receiver.StartReceiving (tty) ;
   loop
      services.InPacket.Get( mypkt );
      Put_Line("Another packet") ;
   end loop ;
end Leanlight ;

