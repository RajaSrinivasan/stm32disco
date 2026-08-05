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
   byte : System.Storage_Elements.Storage_Element ;
   count : Integer := 0 ;
begin
   Byte_IO.Open( ttybytesF , Byte_Io.In_File , tty );
   loop
      Byte_IO.Read( ttybytesF , byte );
      Put( hex.Image(Unsigned_8(byte))) ;
      count := count + 1 ;
      if Byte = 16#0a#
      then
         count := 0 ;
         Put_Line(">");
      end if ;
   end loop ;
end Capture;

