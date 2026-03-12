with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;
with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;
with terminal;
with cmd ;

procedure cli is
   External_LED : STM32.Board.User_LED renames STM32.Device.PC1 ;

begin
   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;

   terminal.Initialize ;
   loop
      declare
         req : String := terminal.Receive ;
      begin
         cmd.Execute( req ); 
      end ;
   end loop;

end cli;