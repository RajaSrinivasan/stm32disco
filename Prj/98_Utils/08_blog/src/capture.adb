with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_Io; use Ada.Text_Io ;
--with Ada.Integer_Text_Io; use Ada.Integer_Text_IO ;
with hex ; use hex ;
with Ada.Sequential_IO;

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces; use Interfaces;
with Interfaces.C ; use Interfaces.C;
with getset ;
procedure Capture is
   tty : constant String := Ada.Command_Line.Argument(1);
   package Byte_IO is new Ada.Sequential_IO (System.Storage_Elements.Storage_Element);
   ttybytesF : Byte_IO.File_Type;
   byte, mtype, packetlen : System.Storage_Elements.Storage_Element ;

   buffer : array( 1..128 ) of System.Storage_Elements.Storage_Element ;
   pktlen : Integer ;

   procedure Begin_Packet is
   begin
      loop
         Byte_Io.Read( ttybytesF , byte );
         if byte = 16#55#
         then
            return ;
         end if ;
         Put("? "); Put(hex.Image(Unsigned_8(byte))) ; Put(" ");
      end loop ;      
   end Begin_Packet;

   procedure Packet_Header is
   begin
      Byte_Io.Read( ttybytesF , mtype );
      Put("MType "); Put(hex.Image(Unsigned_8(mtype))) ; Put(" ");
      Byte_Io.Read( ttybytesF , packetlen );
      Put("Len "); Put(hex.Image(Unsigned_8(packetlen))) ; Put(" ");
   end Packet_Header ;

   procedure Packet_Body is
      Status : Int;
      vbat, temp : Int ;
      vbatf, tempf : Interfaces.C.double ;
   begin
      pktlen := 0 ;
      for numbytes in 1..Integer(packetlen)
      loop
         Byte_Io.Read( ttybytesF , byte );
         pktlen := pktlen + 1 ;
         Put(hex.Image(Unsigned_8(byte))) ;
      end loop ;
      Put(" Checksum : "); Put(hex.Image(Unsigned_8(byte))) ; Put(" "); Put_Line(">");
      status := getset.GetSensorsOnBoard (buffer(buffer'first)'Address , Int(pktlen-1) , vbat , temp , vbatf , tempf );
      if Status < 0
      then
         Put_Line("Error unpacking " & Status'Image ); 
      else
         Put_Line ("Vbat " & Vbat'Image & " Vbatf " & Vbatf'Image & " Temp " & Temp'Image & " Tempf " & Tempf'Image );
      end if ;
   end Packet_Body ;

begin
   Byte_IO.Open( ttybytesF , Byte_Io.In_File , tty );
   loop
      Begin_Packet ;
      Packet_Header ;
      Packet_Body ;
   end loop ;
end Capture;

