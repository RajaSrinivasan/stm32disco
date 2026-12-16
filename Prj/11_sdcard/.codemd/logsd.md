```{.ada .bg-beige #lst-patterns lst-cap="Periodic logging to sdcard"}
File : sdcard_log.adb

0083 |    Start := Clock;
0084 |    Next  := Start;
0085 | 
0086 |    loop
0087 |       Sample := Sample + 1;
0088 |       declare
0089 |          Uptime_Ms : constant Natural :=
0090 |            Natural (To_Duration (Clock - Start) * 1000);
0091 |          Row : constant String :=
0092 |            Img (Sample) & "," & Img (Uptime_Ms) & ASCII.LF;
0093 |       begin
0094 |          SD_Log.Append (Header, Row, Status, File_Path => File_Path);
0095 |          if Status = SD_Log.OK then
0096 |             Turn_Off (Red_LED);
0097 |          else
0098 |             Turn_On (Red_LED);
0099 |          end if;
0100 | 
0101 |          Log ("Sample " & Img (Sample) & " uptime_ms=" & Img (Uptime_Ms)
0102 |               & " SD=" & Status'Image,
0103 |               (if Status = SD_Log.OK then INFORMATIONAL else ERROR));
0104 |       end;
0105 | 
0106 |       delay until Clock + Milliseconds (80);
0107 |       Turn_Off (Orange_LED);
0108 | 
0109 |       Next := Next + Period;
0110 |       delay until Next;
0111 |    end loop;
```
