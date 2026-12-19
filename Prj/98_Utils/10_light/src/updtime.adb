with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_Io; use Ada.Text_Io ;
with Ada.Float_Text_IO ; use Ada.Float_Text_IO ;
with Ada.Calendar ; 
with Gnat.Calendar ; use Gnat.Calendar ;
with Gnat.Calendar.Time_Io; use Gnat.Calendar.Time_IO ;

with gnat.Calendar.Time_Io ;

with hex ; use hex ;
with Ada.Sequential_IO;

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces; use Interfaces;
with Interfaces.C ; use Interfaces.C;
with getset ;
with services ;
with pkts ;
procedure updtime is
   tty : constant String := Ada.Command_Line.Argument(1);
   period : Integer := 60 ;
   sleeptime : duration := duration( period * 60.0 );
   buffer : System.Storage_Elements.Storage_Array(1..pkts.MAX_SIZE) ;

   procedure Send_Time is

      Year       : Ada.Calendar.Year_Number;
      Month      : Ada.Calendar.Month_Number;
      Day        : Ada.Calendar.Day_Number;
      Hour       : Hour_Number;
      Minute     : Minute_Number;
      Second     :  Second_Number;
      Sub_Second :  Second_Duration ;

      now : Ada.Calendar.Time := Ada.Calendar.Clock ;
      mypkt : pkts.Packet ;
      Status : Int ;
   -- codemd: begin segment=updclock caption="Periodically send the time to the micro"
   begin
      Gnat.Calendar.Split( now , Year, Month 
                         , Day , Hour, Minute, Second, Sub_Second ) ;
      Status := getset.SetTimestamp( 
               buffer(buffer'first)'Address , Int(buffer'Length) ,
               Int(Year) , Int(Month) , Int(Day) , 
               Int(Hour) , Int(Minute) , Int(Second)) ;
     if Status <= 0 then
        Put_Line("Error packing Timestamp");
        return ;
      end if ;
      Put_Line("Timestamp Packed length " & Status'Image) ;
      mypkt.Set( buffer(1..Storage_Count(Status)) , pkts.Msg_DateTime ) ;
      services.OutPacket.Send (mypkt ) ;
      Put_Line("Timestamp Packet Sent") ;
   end Send_Time ;
   -- codemd: end

begin
   services.Set_Device(tty);
   services.OutPacket.Init ;
   if Ada.Command_Line.Argument_Count > 1
   then
      period := Integer'Value( Ada.Command_Line.Argument(2) );
      sleeptime := duration( period * 60.0 );
   end if ;

   loop
      Send_Time ;
      delay sleeptime ;
   end loop ;

end updtime;

