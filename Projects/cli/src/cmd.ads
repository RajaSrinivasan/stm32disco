package cmd is
   type SplitterType is
   record
      length : Integer := 0 ;
      ptr    : Integer := 0 ;
   end record ;

   procedure Execute( cmdline : String );
   procedure Help;
   procedure Version ;
   procedure Random ;
   procedure led( cmdline : String ; work : in out SplitterType ) ;     
end cmd ;