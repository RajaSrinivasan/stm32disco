------------------------------------------------------------------------------
--  Linux companion of Prj/12_spiproj.
--
--  usage: weather <tty> [csvfile]
--
--  Reads the binary log (toolkit.datalogs on USART3) of the weather
--  monitor, decodes each msg_Weather record with the nanopb shim, prints it
--  and appends it to a CSV file (default weather.csv). The host clock is
--  sent to the board as Msg_DateTime at start and every 60 records (about
--  10 minutes) so the board RTC, and the timestamps in the records, follow
--  the host.
------------------------------------------------------------------------------

with Ada.Command_Line;  use Ada.Command_Line;
with Ada.Text_IO;       use Ada.Text_IO;
with Ada.Directories;
with Ada.Calendar;
with GNAT.Calendar;     use GNAT.Calendar;
with GNAT.Calendar.Time_IO;

with System.Storage_Elements; use System.Storage_Elements;
with Interfaces;              use Interfaces;
with Interfaces.C;            use Interfaces.C;

with hex;      use hex;
with getset;
with services;
with pkts;

procedure Weather is

   CSV_Header : constant String :=
     "host_time,board_time,sample,seconds,temp_c,pressure_pa,humidity_pct,sd_ok";

   buffer : System.Storage_Elements.Storage_Array (1 .. pkts.MAX_SIZE);
   pktlen : Storage_Count;
   mtype  : Storage_Element;
   mypkt  : pkts.Packet;
   Status : Int;

   csvfile  : File_Type;
   pktcount : Natural := 0;

   function Trimmed (Value : Long_Integer) return String is
      Img : constant String := Value'Image;
   begin
      return (if Img (Img'First) = ' ' then Img (Img'First + 1 .. Img'Last) else Img);
   end Trimmed;

   function Fixed_2 (Hundredths : Long_Integer) return String is
      Mag  : constant Long_Integer := abs Hundredths;
      Frac : constant Long_Integer := Mag mod 100;
   begin
      return (if Hundredths < 0 then "-" else "") & Trimmed (Mag / 100) & "."
        & (if Frac < 10 then "0" else "") & Trimmed (Frac);
   end Fixed_2;

   function Two (Value : Int) return String is
      Img : constant String := Trimmed (Long_Integer (Value));
   begin
      return (if Img'Length < 2 then "0" & Img else Img);
   end Two;

   -- codemd: begin segment=weatherdecode caption="Decode a weather record on the host"
   procedure Decode_Weather is
      yy, mm, dd, hh, min, ss : Int;
      sample, seconds         : Unsigned_32;
      temp_c100               : Integer_32;
      pressure_pa             : Unsigned_32;
      humidity_p100           : Unsigned_32;
      sd_ok                   : Int;
      now : constant Ada.Calendar.Time := Ada.Calendar.Clock;
   begin
      --  LENGTH counts the trailing checksum byte as well
      Status :=
        getset.GetWeather
          (buffer (buffer'First)'Address, Int (pktlen) - 1,
           yy, mm, dd, hh, min, ss,
           sample, seconds, temp_c100, pressure_pa, humidity_p100, sd_ok);
      if Status < 0 then
         Put_Line ("Error unpacking weather record " & Status'Image);
         return;
      end if;
      declare
         Row : constant String :=
           GNAT.Calendar.Time_IO.Image (now, "%Y-%m-%dT%H:%M:%S")
           & "," & Trimmed (Long_Integer (yy)) & "-" & Two (mm) & "-" & Two (dd)
           & "T" & Two (hh) & ":" & Two (min) & ":" & Two (ss)
           & "," & Trimmed (Long_Integer (sample))
           & "," & Trimmed (Long_Integer (seconds))
           & "," & Fixed_2 (Long_Integer (temp_c100))
           & "," & Trimmed (Long_Integer (pressure_pa))
           & "," & Fixed_2 (Long_Integer (humidity_p100))
           & "," & (if sd_ok /= 0 then "1" else "0");
      begin
         Put_Line (Row);
         Put_Line (csvfile, Row);
         Flush (csvfile);
      end;
   end Decode_Weather;
   -- codemd: end

   procedure Send_Time is
      Year       : Ada.Calendar.Year_Number;
      Month      : Ada.Calendar.Month_Number;
      Day        : Ada.Calendar.Day_Number;
      Hour       : Hour_Number;
      Minute     : Minute_Number;
      Second     : Second_Number;
      Sub_Second : Second_Duration;
   begin
      GNAT.Calendar.Split
        (Ada.Calendar.Clock, Year, Month, Day, Hour, Minute, Second, Sub_Second);
      Status :=
        getset.SetTimestamp
          (buffer (buffer'First)'Address, Int (buffer'Length),
           Int (Year), Int (Month), Int (Day),
           Int (Hour), Int (Minute), Int (Second));
      if Status <= 0 then
         Put_Line ("Error packing Timestamp");
         return;
      end if;
      mypkt.Set (buffer (1 .. Storage_Count (Status)), pkts.Msg_DateTime);
      services.OutPacket.Send (mypkt);
      Put_Line ("Timestamp sent");
   end Send_Time;

begin
   if Argument_Count < 1 then
      Put_Line ("usage: weather <tty> [csvfile]");
      Set_Exit_Status (Failure);
      return;
   end if;

   declare
      csvname : constant String :=
        (if Argument_Count >= 2 then Argument (2) else "weather.csv");
   begin
      if Ada.Directories.Exists (csvname) then
         Open (csvfile, Append_File, csvname);
      else
         Create (csvfile, Out_File, csvname);
         Put_Line (csvfile, CSV_Header);
      end if;
      Put_Line ("Logging to " & csvname);
   end;

   services.Set_Device (Argument (1));
   services.Receiver.StartReceiving;
   services.OutPacket.Init;
   Send_Time;

   loop
      services.InPacket.Get (mypkt);
      pkts.Retrieve (mypkt, buffer, pktlen, mtype);
      if mtype = pkts.msg_Weather then
         Decode_Weather;
         pktcount := pktcount + 1;
         if pktcount mod 60 = 0 then
            Send_Time;
         end if;
      else
         Put ("Mtype = " & hex.Image (mtype) & " Len = "
              & hex.Image (Unsigned_8 (pktlen)) & " ");
         for i in 1 .. pktlen loop
            Put (hex.Image (buffer (Storage_Offset (i))));
         end loop;
         New_Line;
      end if;
   end loop;
end Weather;
