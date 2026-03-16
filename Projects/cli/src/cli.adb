with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;

with cmd ;

with support.led; use support.led;
pragma Elaborate (support.led);
with terminal;

procedure cli is
begin
   loop
      declare
         Req : String := terminal.Receive;
      begin
         cmd.Execute( Req );
      end ;
   end loop ;

end cli ;