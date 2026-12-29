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

   -- codemd: begin segment=tempunpack caption="Unpack the nanoprotobuf buffer and extract the temperature"
   procedure Packet_Body is
      Status : Int;
      yy , mm , dd , hh , min , ss  : Int ;
      value : Interfaces.C.double ;
   begin
      buffer(1) := mtype ;
      buffer(2) := packetlen ;
      pktlen := 2 ;
      for numbytes in 1..Integer(packetlen)
      loop
         Byte_Io.Read( ttybytesF , byte );
         pktlen := pktlen + 1 ;
         buffer(pktlen) := byte ;
         Put(hex.Image(Unsigned_8(byte))) ;
      end loop ;
      Put(" Checksum : "); Put(hex.Image(Unsigned_8(byte))) ; Put(" "); Put_Line(">");
      declare
         cs : Unsigned_8 := 0;
      begin
         if packetlen = 0 then
            Put_Line("Checksum error; packet dropped");
            return;
         end if;
         for i in 1 .. pktlen - 1 loop
            cs := cs + Unsigned_8 (buffer (i));
         end loop;
         if cs /= Unsigned_8 (buffer (pktlen)) then
            Put_Line("Checksum error; packet dropped");
            return;
         end if;
      end;
      status := getset.GetTemperature (buffer(3)'Address , Int(pktlen-3) , 
                                       yy , mm , dd , hh , min , ss , value);
      -- codemd: end

      if Status < 0
      then
         Put_Line("Error unpacking " & Status'Image ); 
      else
         Put( hh'Image ) ; Put(":") ;
         Put( min'Image ) ; Put(":") ;
         Put( ss'Image ) ; Put(": ") ; 
         Put( " Temp " );
         Put(Float(value),aft=>2,exp=>0);
         New_Line;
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

