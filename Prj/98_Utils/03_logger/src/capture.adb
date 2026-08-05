with Ada.Command_Line ; use Ada.Command_Line ;
with Text_Io; Use Text_Io ;
procedure Capture is
   tty : constant String := Ada.Command_Line.Argument(1);
   ttyfile : File_Type ;
   c : Character ;
begin
   Open( ttyfile , In_File , tty );
   while not End_Of_File(ttyfile)
   loop
      Get(ttyfile, c);
      if c = ASCII.CR
      then
         New_Line ;
         Get(ttyfile, c);
         if c /= ASCII.LF
         then
            Put(c);
         end if ;
      else
         Put(c);
      end if ;
   end loop ;
end Capture;
