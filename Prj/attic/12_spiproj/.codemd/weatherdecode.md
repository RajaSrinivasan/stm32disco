```{.ada .bg-beige #lst-patterns lst-cap="Decode a weather record on the host"}
File : weather.adb

0065 |    procedure Decode_Weather is
0066 |       yy, mm, dd, hh, min, ss : Int;
0067 |       sample, seconds         : Unsigned_32;
0068 |       temp_c100               : Integer_32;
0069 |       pressure_pa             : Unsigned_32;
0070 |       humidity_p100           : Unsigned_32;
0071 |       sd_ok                   : Int;
0072 |       now : constant Ada.Calendar.Time := Ada.Calendar.Clock;
0073 |    begin
0074 |       --  LENGTH counts the trailing checksum byte as well
0075 |       Status :=
0076 |         getset.GetWeather
0077 |           (buffer (buffer'First)'Address, Int (pktlen) - 1,
0078 |            yy, mm, dd, hh, min, ss,
0079 |            sample, seconds, temp_c100, pressure_pa, humidity_p100, sd_ok);
0080 |       if Status < 0 then
0081 |          Put_Line ("Error unpacking weather record " & Status'Image);
0082 |          return;
0083 |       end if;
0084 |       declare
0085 |          Row : constant String :=
0086 |            GNAT.Calendar.Time_IO.Image (now, "%Y-%m-%dT%H:%M:%S")
0087 |            & "," & Trimmed (Long_Integer (yy)) & "-" & Two (mm) & "-" & Two (dd)
0088 |            & "T" & Two (hh) & ":" & Two (min) & ":" & Two (ss)
0089 |            & "," & Trimmed (Long_Integer (sample))
0090 |            & "," & Trimmed (Long_Integer (seconds))
0091 |            & "," & Fixed_2 (Long_Integer (temp_c100))
0092 |            & "," & Trimmed (Long_Integer (pressure_pa))
0093 |            & "," & Fixed_2 (Long_Integer (humidity_p100))
0094 |            & "," & (if sd_ok /= 0 then "1" else "0");
0095 |       begin
0096 |          Put_Line (Row);
0097 |          Put_Line (csvfile, Row);
0098 |          Flush (csvfile);
0099 |       end;
0100 |    end Decode_Weather;
```
