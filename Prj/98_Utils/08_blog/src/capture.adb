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
   begin
      for numbytes in 1..Integer(packetlen)
      loop
         Byte_Io.Read( ttybytesF , byte );
         Put( hex.Image(Unsigned_8(byte))) ;
      end loop ;
      Put(" Checksum : "); Put(hex.Image(Unsigned_8(byte))) ; Put(" ");
   end Packet_Body ;

begin
   Byte_IO.Open( ttybytesF , Byte_Io.In_File , tty );
   loop
      Begin_Packet ;
      Packet_Header ;
      Packet_Body ;
      Put_Line(">");
   end loop ;
end Capture;

