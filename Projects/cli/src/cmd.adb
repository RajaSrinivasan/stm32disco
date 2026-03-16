with GNAT.Source_Info ;
with terminal ;
with support ;
with support.rng ;
with support.led ;

package body cmd is 

   version_string : constant String := "0.1.0 " ;
   crlf : constant String := ASCII.CR & ASCII.LF ;
   bd : constant String := gnat.Source_Info.Compilation_Date & " " & gnat.Source_Info.Compilation_Time ;



   procedure Split( cmd : String ;
                    work : in out SplitterType ;
                    from, to : out Integer ) is
   begin
      if work.ptr > cmd'last then
         from := cmd'last + 1 ; to := -1 ; 
         return ;
      end if ;

      while work.ptr <= cmd'last and then cmd(work.ptr) = ' ' loop
         work.ptr := work.ptr + 1 ;
      end loop ;
   
      for c in work.ptr .. cmd'last loop
         if cmd(c) = ' ' then
            from := work.ptr ; to := c - 1 ;
            work.ptr := c + 1 ;
            return ;
         elsif c = cmd'last then
            from := work.ptr ; to := c ;
            work.ptr := c + 1 ;
            return ;
         end if ;
      end loop ;
      -- Should never get here
      from := cmd'last + 1 ;
      to := 0 ;
   end Split ;                 

   procedure New_Line is
   begin
      terminal.Send( crlf );
   end New_Line ;

   procedure Execute( cmdline : String ) is
      work : SplitterType ;
      strfrom, strto : Integer := cmdline'last + 1;
   begin
      work.length := cmdline'length ;
      work.ptr := cmdline'first ;
      Split ( cmdline , work , strfrom , strto ) ;      
      if strfrom > cmdline'last 
      then
         return ;
      end if ;

      if cmdline( strfrom .. strto ) = "help" then
         Help ;
         return ;
      elsif cmdline( strfrom .. strto ) = "version" then
         Version ;
         return ;
      elsif cmdline( strfrom .. strto ) = "random" then
         Random ;
         return ;
      elsif cmdline( strfrom .. strto  ) = "led" then
         led( cmdline , work) ;
      end if ;

      Help ;

   end Execute ;

   procedure Help is
   begin
      New_Line ;
      terminal.Send("help    - Display this help message");
      New_Line ;
      terminal.Send("version - Display version information");
      New_Line ;
      terminal.Send("random  - Display a random number");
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
   procedure Random is 
   begin
      New_Line ;
      terminal.Send("Next : " ) ;
      terminal.Send( support.rng.Random'Image ) ;
      New_Line ;   
   end Random ;
   procedure led( cmdline : String ; work : in out SplitterType) is
   begin
      New_Line ;
      terminal.Send("Not Implemented" ) ;
      New_Line ;
   end led ;


end cmd ;