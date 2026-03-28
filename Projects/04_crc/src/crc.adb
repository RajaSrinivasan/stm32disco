with support.rtclsi ;

with support.led ; use support.led;
pragma Elaborate(support.led) ;

with support.cli ;
with cmd ;
pragma Elaborate(support.cli) ;

procedure Crc is
begin
   support.rtclsi.Set_Date (Year => 26, Month => 03, Day => 27 , Weekday => 5 ) ;
   support.rtclsi.Set_Time (Hour => 17, Minute => 50 , Second => 0) ;
   loop
      declare
         Req : String := support.cli.Receive;
      begin
         cmd.Execute( Req );
      end ;
   end loop ;

end Crc;
