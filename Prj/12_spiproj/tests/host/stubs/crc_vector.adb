--  Print the bootloader's CRC32 of a file, to compare with
--  tools/elf_hashes.py crc32_stm32.   usage: crc_vector FILE
with Ada.Command_Line;
with Ada.Streams;           use Ada.Streams;
with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;
with Ada.Text_IO;
with Interfaces;            use Interfaces;
with Bytes;
with CRC32;

procedure CRC_Vector is
   F    : File_Type;
   Buf  : Stream_Element_Array (1 .. 509);  --  odd size: exercises the tail
   Last : Stream_Element_Offset;
   Acc  : CRC32.Accumulator;
   Hex  : constant String := "0123456789abcdef";
   V    : Unsigned_32;
   Img  : String (1 .. 8);
begin
   CRC32.Reset (Acc);
   Open (F, In_File, Ada.Command_Line.Argument (1));
   while not End_Of_File (F) loop
      Read (F, Buf, Last);
      declare
         Chunk : Bytes.Arr (0 .. Natural (Last) - 1);
      begin
         for I in Chunk'Range loop
            Chunk (I) := Unsigned_8 (Buf (Stream_Element_Offset (I) + 1));
         end loop;
         CRC32.Append (Acc, Chunk);
      end;
   end loop;
   Close (F);
   V := CRC32.Finish (Acc);
   for I in reverse Img'Range loop
      Img (I) := Hex (Natural (V mod 16) + 1);
      V := V / 16;
   end loop;
   Ada.Text_IO.Put_Line (Img);
end CRC_Vector;
