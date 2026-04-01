with support.cli ; use support.cli ;
with cmd ; use cmd ;

package body support.services is

   cli_Service : cli_Service_Type ;

   task body cli_Service_Type is
   begin
      loop
         declare
            Req : String := Receive;
         begin
            cmd.Execute( Req );
         end ;
      end loop ;
   end cli_Service_Type;

end support.services ;