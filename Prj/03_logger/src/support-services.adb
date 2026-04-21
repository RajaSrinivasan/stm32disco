with support.cli ; use support.cli ;
with cmd ; use cmd ;

package body support.services is

   cli_Service : cli_Service_Type ;

   -- codemd: begin segment=clitask caption="Convert cli to a task"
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
   -- codemd: end
   
end support.services ;