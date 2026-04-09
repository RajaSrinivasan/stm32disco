with STM32.Board; use STM32.Board;
with Serial_IO ; use Serial_IO ;


with Serial_IO.Nonblocking ; use Serial_IO.Nonblocking ;
with Message_Buffers ; use Message_Buffers;

package body support.logs is

   crlf : constant String := ASCII.CR & ASCII.LF ;
   Incoming : aliased message_buffers.Message (Physical_Size => 4 );  -- arbitrary size
   Outgoing : aliased message_buffers.Message (Physical_Size => 160 );  -- arbitrary size

   procedure Initialize is
   begin   
      Serial_IO.Initialize_Hardware (Peripheral_logs);
      Serial_IO.Configure (COM_logs.Device, Baud_Rate => 115_200);
   end Initialize;

   procedure New_Line is
   begin
      Put(crlf);
   end New_Line ;

   procedure Put (This : String) is
   begin
      Set (Outgoing, To => This);
      Send (COM_logs, Outgoing'Unchecked_Access);
      Outgoing.Await_Transmission_Complete;
   end Put ;

   procedure Put_Line (This : String) is
   begin
      Put (This);
      New_Line ;
   end Put_Line ;
   
begin
   Initialize ;
end support.logs ;