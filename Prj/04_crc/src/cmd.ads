package cmd is
   type SplitterType is
   record
      length : Integer := 0 ;
      ptr    : Integer := 0 ;
   end record ;

   procedure Execute( cmdline : String );

end cmd ;