with cmd ;
package body terminal.Serve IS

   task body Execute is
      Req : String := "" ;
   begin
      loop
         Req := terminal.Receive ;
         cmd.Execute( Req );
      end loop ;
   end Execute ;

end terminal.Serve ;