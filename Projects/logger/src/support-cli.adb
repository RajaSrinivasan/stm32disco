with STM32.Board; use STM32.Board;
with Serial_IO ; use Serial_IO ;
with Peripherals_Nonblocking ; use Peripherals_Nonblocking ;
with Serial_IO.Nonblocking ; use Serial_IO.Nonblocking ;
with Message_Buffers ; use Message_Buffers;
package body support.cli is 

  prompt : constant String := "cli> " ;

  Incoming : aliased message_buffers.Message (Physical_Size => 80 );  -- arbitrary size
  Outgoing : aliased message_buffers.Message (Physical_Size => 160);  -- arbitrary size

  procedure Initialize is
  begin   
      Serial_IO.Initialize_Hardware (Peripherals_Nonblocking.Peripheral_cli);
      Serial_IO.Configure (COM_cli.Device, Baud_Rate => 115_200);
      Incoming.Set_Terminator (To => ASCII.CR);
  end Initialize;

   procedure Send (This : String) is
   begin
      Set (Outgoing, To => This);
      Send (COM_cli, Outgoing'Unchecked_Access);
      Outgoing.Await_Transmission_Complete;
   end Send ;

   function Receive return String is
   begin       
      Send( prompt ) ;
      Receive (COM_cli, Incoming'Unchecked_Access);
      Incoming.Await_Reception_Complete;
      return Incoming.Content;
   end Receive;

begin
   Initialize ;
end support.cli ;