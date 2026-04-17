with STM32.Board ;
with STM32.GPIO ;
with GNAT.Source_Info ;
with terminal ;
with support ;
with support.rng ;
with support.led ;

package body cmd is 

   use STM32.board ; 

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

   -- Command executors

   procedure Help;
   procedure Version ;
   procedure Random ;
   procedure led( cmdline : String ; work : in out SplitterType ) ;     

   --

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

-- codemd: begin segment=cmdanalysis caption="Dispatch based on the command"
      if cmdline( strfrom .. strto ) = "help" then
         Help ;
         return ;
      elsif cmdline( strfrom .. strto ) = "version" then
         Version ;
         return ;
      elsif cmdline( strfrom .. strto ) = "random" then
         Random ;
         return ;
-- codemd: end

      elsif cmdline( strfrom .. strto  ) = "led" then
         led( cmdline , work) ;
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
      terminal.Send("random  - Display a random number");
      New_Line ;      
      terminal.Send("led     - [blue|green|red|orange|ext] toggles the led");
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

   -- codemd: begin segment=cmdrandom caption="Generate the next random number"   
   procedure Random is 
   begin
      New_Line ;
      terminal.Send("Next : " ) ;
      terminal.Send( support.rng.Random'Image ) ;
      New_Line ;   
   end Random ;
   -- codemd: end

   procedure led( cmdline : String ; work : in out SplitterType) is
      strfrom, strto : Integer := cmdline'last + 1;
   begin
      -- codemd: begin segment=multiword caption="Multiword commands and dispatch"
      Split ( cmdline , work , strfrom , strto ) ;      
      if strfrom > cmdline'last 
      then
         New_Line ;
         terminal.Send("which LED?");
         New_Line ;
         return ;
      end if ;

      if cmdline( strfrom .. strto ) = "blue" then
         stm32.GPIO.Toggle( BLUE_LED ) ;
      elsif cmdline( strfrom .. strto ) = "red" then
         stm32.GPIO.Toggle( RED_LED ) ;
      elsif cmdline( strfrom .. strto ) = "green" then 
         stm32.GPIO.Toggle( GREEN_LED ) ;
      elsif cmdline( strfrom .. strto ) = "orange" then
         stm32.GPIO.Toggle( orange_LED ) ;
      elsif cmdline( strfrom .. strto ) = "ext" then
         stm32.GPIO.Toggle( support.led.status_led ) ;
      -- codemd: end
      else
         New_Line ;
         terminal.Send("LED not recognized");
      end if ;
      New_Line ;
   end led ;


end cmd ;