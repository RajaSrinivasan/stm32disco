with STM32.Board; use STM32.Board;
with Serial_IO ; use Serial_IO ;


with Serial_IO.Nonblocking ; use Serial_IO.Nonblocking ;
with Message_Buffers ; use Message_Buffers;

with toolkit.cli.cmd ;
package body toolkit.cli is
   prompt : constant String := "cli> " ;

   Incoming : aliased message_buffers.Message (Physical_Size => 80 );  -- arbitrary size
   Outgoing : aliased message_buffers.Message (Physical_Size => 160);  -- arbitrary size

  procedure Initialize is
  begin   
      Serial_IO.Initialize_Hardware (Peripheral_cli);
      Serial_IO.Configure (COM_cli.Device, Baud_Rate => 115_200);
      Incoming.Set_Terminator (To => ASCII.CR);
  end Initialize;

   procedure Put (This : String) is
   begin
      Set (Outgoing, To => This);
      Serial_Io.Nonblocking.Send (COM_cli, Outgoing'Unchecked_Access);
      Outgoing.Await_Transmission_Complete;
   end Put ;

   procedure New_Line is
   begin
      Put(crlf);
   end New_Line ;

   procedure Put_Line( This : String ) is
   begin
      Put(This) ;
      Put(crlf) ;
   end Put_Line ;

   function Receive return String is
   begin       
      Put( prompt ) ;
      Serial_Io.NonBlocking.Receive (COM_cli, Incoming'Unchecked_Access);
      Incoming.Await_Reception_Complete;
      return Incoming.Content;
   end Receive;



   Service : Service_Type ;
   task body Service_Type is
   begin
      loop
         declare
            Req : String := Receive;
         begin
            toolkit.cli.cmd.Execute( Req );
         end ;
      end loop ;
   end Service_Type;

begin
   Initialize ;
end toolkit.cli ;
