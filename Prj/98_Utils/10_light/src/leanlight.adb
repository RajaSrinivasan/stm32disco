with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_Io; use Ada.Text_Io ;
with Ada.Float_Text_IO ; use Ada.Float_Text_IO ;
with Ada.Calendar ; 
with Gnat.Calendar ; use Gnat.Calendar ;
with Gnat.Calendar.Time_Io; use Gnat.Calendar.Time_IO ;

with gnat.Calendar.Time_Io ;
--with Ada.Integer_Text_Io; use Ada.Integer_Text_IO ;
with hex ; use hex ;
with Ada.Sequential_IO;

with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces; use Interfaces;
with Interfaces.C ; use Interfaces.C;
with getset ;
with services ;
with pkts ;

procedure LeanLight is
   tty : constant String := Ada.Command_Line.Argument(1);

   logfileno : Unsigned_8 := 0 ;
   recordsinlogfile : Integer := 0 ;
   logfilebasename : constant String := "lightlog." ;
   logfile : File_Type ;
   buffer : System.Storage_Elements.Storage_Array(1..pkts.MAX_SIZE) ;
   pktlen : Storage_Count ;
   mtype : Storage_Element ;

   mypkt : pkts.Packet ;
   Status : Int ;

   pktcount : Integer := 0 ;

   function GetLight
     (buffer      : System.Address;
      buflen      : int;
      ch0, ch1    : out Unsigned_32 ;
      lux, luxir  : out Interfaces.C.double ) return int
   with Import => True, Convention => C, External_name => "GetLight";

   procedure LogRollover is
   begin
      Close(logfile) ;
      logfileno := logfileno + 1 ;
      Create( logfile , Out_File , logfilebasename & hex.Image(logfileno)) ;
      Put_Line( logfile , gnat.Calendar.Time_Io.Image
                            (Ada.Calendar.Clock, Picture =>  ISO_Date & " " & ISO_Time ) ) ;
      Put_Line("Creating " & Name(logfile) );
   end LogRollover;
   procedure Decode_Packet is
     ch0, ch1 : Unsigned_32 ;
     lux, luxir : Interfaces.C.double ;

     now : Ada.Calendar.Time ;
   begin
      Status := getset.GetLight (buffer(buffer'first)'Address , Int(pktlen) , ch0 , ch1 , lux , luxir ) ;
      now := Ada.Calendar.Clock ;
      Put( logfile , gnat.Calendar.Time_Io.Image(now , "%Y-%m-%dT%H:%M:%S ; ") ); 
      if Status < 0
      then
         Put_Line("Error unpacking " & Status'Image );
      else
         recordsinlogfile := @ + 1 ;
         Put(logfile , "ch0 ; ") ; Put(logfile ,  ch0'Image ) ; Put(logfile , " ; ") ;
         Put(logfile , " ch1 ; ") ; Put(logfile ,  ch1'Image ) ; Put(logfile , " ; ") ;
         Put(logfile , " lux ; ") ; Put(logfile ,  float(lux) , aft => 2 , exp => 0 ) ; Put(logfile , " ; ") ;
         Put(logfile , " luxir ; "); Put( logfile , float(luxir) , aft => 2 , exp => 0 ); Put(logfile , " ; ") ;
         New_Line (logfile);
         if recordsinlogfile mod 1000 = 0
         then
            LogRollover ;
            recordsinlogfile := 0 ;
         end if ;
      end if ;
   end Decode_Packet ;

   procedure Send_Time is

      Year       : Ada.Calendar.Year_Number;
      Month      : Ada.Calendar.Month_Number;
      Day        : Ada.Calendar.Day_Number;
      Hour       : Hour_Number;
      Minute     : Minute_Number;
      Second     :  Second_Number;
      Sub_Second :  Second_Duration ;

      now : Ada.Calendar.Time := Ada.Calendar.Clock ;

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
   services.Receiver.StartReceiving  ;
   services.OutPacket.Init ;
   Send_Time ;
   Create( logfile , Out_File , logfilebasename & hex.Image(logfileno)) ;
   loop
      services.InPacket.Get( mypkt );
      if mypkt.Status = pkts.ChecksumError then
         Put_Line("Checksum error; packet dropped");
         pkts.Clear (mypkt);
      else
         pkts.Retrieve( mypkt , buffer , pktlen , mtype );
         Put( "Mtype = "); Put( hex.Image( mtype )) ;
         Put( " Len = ") ; Put( hex.Image( Unsigned_8( pktlen ))) ;
         Put(" ");
         for i in 1..pktlen
         loop
            put( hex.Image( buffer(Storage_Offset(i)))) ;
         end loop ;
         New_Line;
         Pragma Debug(Put_Line(" Another packet")) ;
         Decode_Packet ;
      end if;
      pktcount := @ + 1 ;
      -- codemd: begin segment=timeupdper caption="Periodic Time Update"
      if pktcount mod 120 = 0
      then
         Send_Time ;
      end if ;
      -- codemd: end
   end loop ;
end Leanlight ;

