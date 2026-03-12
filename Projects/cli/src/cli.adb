with GNAT.Source_Info ;

with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;
with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;
with terminal;

procedure cli is
   External_LED : STM32.Board.User_LED renames STM32.Device.PC1 ;
   crlf : constant String := ASCII.CR & ASCII.LF ;
   bd : constant String := gnat.Source_Info.Compilation_Date & " " & gnat.Source_Info.Compilation_Time ;
begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;

   terminal.Initialize ;
   loop
      declare
         cmd : String := terminal.Receive ;
      begin
         -- Receive (COM, Incoming'Unchecked_Access);
         -- terminal.Send (ASCII.CR & "Received : " & cmd & ASCII.LF & ASCII.CR);
         if cmd = "version"
         then
            terminal.Send( crlf & bd & crlf );
         else
            terminal.Send( crlf & "Unknown command: " & cmd & crlf );
         end if ;
      end ;
   end loop;

end cli;