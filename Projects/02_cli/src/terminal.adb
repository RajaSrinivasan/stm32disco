
with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;

package body terminal is

  Incoming : aliased message_buffers.Message (Physical_Size => 1024);
  Outgoing : aliased message_buffers.Message (Physical_Size => 1024); 

  prompt : constant String := "cli> " ;

  procedure Initialize is
  begin   
      Serial_IO.Initialize_Hardware (Peripherals_Blocking.Peripheral);
      Serial_IO.Configure (COM.Device, Baud_Rate => 115_200);
      Incoming.Set_Terminator (To => ASCII.CR);
  end Initialize;

   function  Receive return String is
   begin
      Send( prompt );
      Receive (COM, Incoming'Unchecked_Access);
      return Incoming.Content;
   end Receive;

   procedure Send (This : String) is
   begin
      Message_Buffers.Set (Outgoing, To => This);
      Send (COM, Outgoing'Unchecked_Access);
      --  Send won't return until the entire message has been sent
   end Send;


begin
   Initialize ;
end terminal ;