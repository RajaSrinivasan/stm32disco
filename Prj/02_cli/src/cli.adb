with Serial_IO ;

with Serial_IO.Blocking;    use Serial_IO.Blocking;
with Peripherals_Blocking;  use Peripherals_Blocking; -- for COM

with Message_Buffers ;

with cmd ;

with support.led; use support.led;
pragma Elaborate (support.led);

-- codemd: begin segment=interaction caption="Main Loop of interactions"

with terminal;                           -- fundamental operations are abstracted in this package

procedure cli is
begin
   loop
      declare
         Req : String := terminal.Receive;
      begin
         cmd.Execute( Req );
      end ;
   end loop ;
-- codemd: end

end cli ;

