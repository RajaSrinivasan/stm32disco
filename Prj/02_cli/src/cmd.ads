package cmd is

   -- Support for simplistic command line parsing - just split the line into individual
   -- tokens
   type SplitterType is
   record
      length : Integer := 0 ;
      ptr    : Integer := 0 ;
   end record ;

   procedure Execute( cmdline : String );

end cmd ;