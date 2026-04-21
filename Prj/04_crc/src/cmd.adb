with System ; use System;
with System.Storage_Elements ;
with Interfaces; 
with HAL ;
with STM32.Board ;
with STM32.GPIO ;

with GNAT.Source_Info ;

with hex ; use hex ;
with support ; use support;
with support.rng ;
with support.cli ;
with support.rtclsi ;
with support.crc ;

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

         if cmd(c) = '"' then
            for cc in c+1 .. cmd'last loop
               if cmd(cc) = '"' then
                  from := c ; to := cc - 1 ;
                  work.ptr := cc + 1 ;
                  return ;
               end if ;
            end loop ;
         end if ;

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
      support.cli.Send( crlf );
   end New_Line ;

   procedure Help is
   begin
      New_Line ;
      support.cli.Send("help    - Display this help message");
      New_Line ;
      support.cli.Send("version - Display version information");
      New_Line ;
      support.cli.Send("random  - Display a random number");
      New_Line ;      
      support.cli.Send("date    - Display the date or set it with args: yy mm dd dayname. use . to indicate same");
      New_Line ;         
      support.cli.Send("time    - Display the time or set it with args: hh mm ss. use . to indicate same");
      New_Line ;       
      support.cli.Send("led     - [blue|green|red|orange|ext] toggles the led");
      New_Line ;
      support.cli.Send("crc     - calculate the crc of test vectors or supplied string");
      New_Line ;      
   end Help ;

   procedure Version is
   begin
      New_Line ;
      support.cli.Send("Version ");
      support.cli.Send( version_string );
      support.cli.Send( bd );
      New_Line ;
   end Version ;
   procedure Random is 
   begin
      New_Line ;
      support.cli.Send("Next : " ) ;
      support.cli.Send( support.rng.Random'Image ) ;
      New_Line ;   
   end Random ;

   procedure led( cmdline : String ; work : in out SplitterType) is
      strfrom, strto : Integer := cmdline'last + 1;
   begin
      Split ( cmdline , work , strfrom , strto ) ;      
      New_Line ;
      support.cli.Send("Not implemented");
      New_Line ;
   end led ;

   procedure date( cmdline : String ; work : in out SplitterType) is
      use HAL ;
      strfrom, strto : Integer := cmdline'last + 1;
      yy, mm, dd, wd : hal.UInt8 ;
   begin
      Split ( cmdline , work , strfrom , strto ) ;      
      if strfrom <= cmdline'last then
         New_Line ;
         support.rtclsi.Get_Date( yy, mm, dd, wd ) ;
         if cmdline(strfrom .. strto) /= "." then
            yy := UInt8'Value( cmdline(strfrom .. strto) ) ;
         end if ;
         Split ( cmdline , work , strfrom , strto ) ;      
         if strfrom <= cmdline'last then
            if cmdline(strfrom .. strto) /= "." then
               mm := UInt8'Value( cmdline(strfrom .. strto) ) ;
            end if ;         
            Split ( cmdline , work , strfrom , strto ) ;     
            if strfrom <= cmdline'last then
               if cmdline(strfrom .. strto) /= "." then
                  dd := UInt8'Value( cmdline(strfrom .. strto) ) ;
               end if ;
               Split ( cmdline , work , strfrom , strto ) ;     
               if strfrom <= cmdline'last then
                  if cmdline(strfrom .. strto) /= "." then
                     wd := UInt8'Value( cmdline(strfrom .. strto) ) ;
                  end if ;
               end if ;
            end if ;
         end if ;
      else
         New_Line ;
         support.cli.Send( support.rtclsi.Get_Date ); support.cli.Send(" ");
         support.cli.Send( support.rtclsi.Get_Time ); support.cli.Send(" ");
         support.cli.Send( support.rtclsi.TodayName );
         New_Line ;
         return ;
      end if ;
      support.rtclsi.Set_Date( Year => yy, Month => mm, Day => dd, Weekday => wd ) ;

   end date ;

   procedure time( cmdline : String ; work : in out SplitterType) is
      use HAL ;
      strfrom, strto : Integer := cmdline'last + 1;
      hh, mm, ss : hal.UInt8 ;
   begin

      Split ( cmdline , work , strfrom , strto ) ;      
      if strfrom <= cmdline'last then
         New_Line ;
         support.rtclsi.Get_Time( hh, mm, ss ) ;
         if cmdline(strfrom .. strto) /= "." then
            hh := UInt8'Value( cmdline(strfrom .. strto) ) ;
         end if ;
         Split ( cmdline , work , strfrom , strto ) ;      
         if strfrom <= cmdline'last then
            if cmdline(strfrom .. strto) /= "." then
               mm := UInt8'Value( cmdline(strfrom .. strto) ) ;
            end if ;         
            Split ( cmdline , work , strfrom , strto ) ;     
            if strfrom <= cmdline'last then
               if cmdline(strfrom .. strto) /= "." then
                  ss := UInt8'Value( cmdline(strfrom .. strto) ) ;
               end if ;
            end if ;
         end if ;
      else
         New_Line ;
         support.cli.Send( support.rtclsi.Get_Time ); support.cli.Send(" ");
         support.cli.Send( support.rtclsi.TodayName );
         New_Line ;
         return ;
      end if ;
      support.rtclsi.Set_Time( Hour => hh, Minute => mm, Second => ss ) ;
   end time ;

   procedure crc( cmdline : String ; work : in out SplitterType) is
      use support.crc ;
      use System.Storage_Elements ;
      use type System.Storage_Elements.Storage_Offset ;
      testvector : aliased constant Block_32 (1..2) := [1 => 16#1234_5678# , 2 => 16#dead_beef#] ;
      testvector2 : aliased constant Block_32 := [1 => 16#1# , 2 => 16#2# , 3 => 16#3# , 4 => 16#4#] ;
      for testvector'Alignment use 4 ;
      for testvector2'Alignment use 4 ;
      result : Interfaces.Unsigned_32 ;

      strfrom, strto : Integer := cmdline'last + 1;


--  Little-Endian (right-justified) — [0x01,0x02,0x03] → 0x00030201
--  Bytes   Input                        CRC
--  ────────────────────────────────────────────────
--  1       [0x01]                       0xC3C5C0CC  ← same as word input 0x00000001
--  2       [0x01,0x02]                  0x63375EC3
--  3       [0x01,0x02,0x03]             0x615EAB4A
--  4       [0x01,0x02,0x03,0x04]        0x1DABE74F
--  5       [0x01..0x05]                 0xBA237BE3
--  6       [0x01..0x06]                 0x5FF5C445
--  7       [0x01..0x07]                 0x5AFE83D0
--  8       [0x01..0x08]                 0xA3141BDA


   vector1 : aliased constant Block_8 := [1 => 16#01# ] ;
   vector2 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# ] ;
   vector3 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# ] ;
   vector4 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# , 4 => 16#04# ] ;
   vector5 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# , 4 => 16#04# , 5 => 16#05# ] ;
   vector6 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# , 4 => 16#04# , 5 => 16#05# , 6 => 16#06# ] ;
   vector7 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# , 4 => 16#04# , 5 => 16#05# , 6 => 16#06# , 7 => 16#07# ] ;
   vector8 : aliased constant Block_8 := [1 => 16#01# , 2 => 16#02# , 3 => 16#03# , 4 => 16#04# , 5 => 16#05# , 6 => 16#06# , 7 => 16#07# , 8 => 16#08# ];
   
   begin

      Split ( cmdline , work , strfrom , strto ) ;      
      if strfrom < cmdline'last then
         if cmdline(strfrom) = '"' then
            result := support.crc.Calculate (cmdline(strfrom+1)'Address , Storage_Offset( strto - strfrom ) ) ;
            New_Line ;
            support.cli.Send(hex.Image(result));
            New_Line ;
         else
            New_Line ;
            declare
               valuestr : aliased String := cmdline(strfrom .. strto)  ;
               value : aliased System.Storage_Elements.Storage_Array(1..Storage_Offset(valuestr'length/2)) := hex.Value (valuestr) ;
            begin
               pragma Debug(support.cli.Send( valuestr )); 
               pragma Debug(New_Line);                
               result := support.crc.Calculate (value'Address , value'Length ) ;
               support.cli.Send(hex.Image(result));
               New_Line ;
            end ;          
         end if ;
         return ;
      end if ; 

      result := support.crc.Calculate (testvector) ;
      New_Line ;
      support.cli.Send("CRC of ");
      support.cli.Send( testVector'Image ) ;
      support.cli.Send(" is ");
      support.cli.Send( hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (testvector2) ;
      support.cli.Send("CRC of ");
      support.cli.Send( testVector2'Image ) ;
      support.cli.Send(" is ");
      support.cli.Send( hex.Image(result) ) ;
      New_Line ;
      result := support.crc.calculate ( testvector'Address , testvector'Length * 4 ) ;
      support.cli.Send( hex.Image(result) ) ;
      New_Line ;
      result := support.crc.calculate ( testvector2'Address , testvector2'Length * 4 ) ;
      support.cli.Send( hex.Image(result) ) ;         
      New_Line ;
      support.cli.Send("Test Vectors");
      New_Line;
      result := support.crc.Calculate (vector1) ;
      support.cli.Send(" 1 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector2) ;
      support.cli.Send(" 2 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector3) ;
      support.cli.Send(" 3 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector4) ;
      support.cli.Send(" 4 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector5) ;
      support.cli.Send(" 5 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector6) ;
      support.cli.Send(" 6 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector7) ;
      support.cli.Send(" 7 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
      result := support.crc.Calculate (vector8) ;
      support.cli.Send(" 8 => ");
      support.cli.Send(hex.Image(result) ) ;
      New_Line ;
   end crc ;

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
      elsif cmdline( strfrom .. strto ) = "version" then
         Version ;
      elsif cmdline( strfrom .. strto ) = "random" then
         Random ;
      elsif cmdline( strfrom .. strto ) = "date" then
         Date ( cmdline , work) ;
      elsif cmdline( strfrom .. strto ) = "time" then
         Time ( cmdline , work) ;
      elsif cmdline( strfrom .. strto  ) = "led" then
         led( cmdline , work) ;
      elsif cmdline( strfrom .. strto  ) = "crc" then
         crc( cmdline , work) ;
      else
         Help ;      
      end if ;
   end Execute ;

end cmd ;