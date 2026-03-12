with GNAT.Source_Info ;
with terminal ;
package body cmd is 

   version_string : constant String := "0.1.0 " ;
   crlf : constant String := ASCII.CR & ASCII.LF ;
   bd : constant String := gnat.Source_Info.Compilation_Date & " " & gnat.Source_Info.Compilation_Time ;

   procedure New_Line is
   begin
      terminal.Send( crlf );
   end New_Line ;

   procedure Execute( cmd : String ) is
      last : integer := cmd'first ;
   begin
   
      if cmd'Length < 1 or not (cmd(cmd'first) in 'a'..'z') then
         Help ;
         return ;
      end if ;

      for ptr in cmd'Range loop
         if cmd(ptr) = ' ' then
            last := ptr - 1 ; exit ;
         elsif ptr = cmd'last then
            last := ptr ; exit ;
         end if ;
      end loop ;

      if  cmd(cmd'first .. last) = "help" 
      then
         Help ;
      elsif cmd(cmd'first .. last) = "version" 
      then            
         Version ;
      elsif cmd(cmd'first .. last) = "led" 
      then
         led( cmd(last + 2 .. cmd'last) ) ;
      else
         Help ;
      end if ;

   end Execute ;

   procedure Help is
   begin
      New_Line ;
      terminal.Send("help    - Display this help message");
      New_Line ;
      terminal.Send("version - Display version information");
      New_Line ;
   end Help ;

   procedure Version is
   begin
      New_Line ;
      terminal.Send("Version ");
      terminal.Send( version_string );
      terminal.Send( bd );
      New_Line ;
   end Version ;

   procedure led( arg : String) is
   begin
      New_Line ;
      terminal.Send("Not Implemented" ) ;
      New_Line ;
   end led ;


end cmd ;