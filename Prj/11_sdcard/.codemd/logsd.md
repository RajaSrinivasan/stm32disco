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
0097 |             Turn_On (Orange_LED);
0098 |          else
0099 |             Turn_On (Red_LED);
0100 |          end if;
0101 | 
0102 |          Log ("Sample " & Img (Sample) & " uptime_ms=" & Img (Uptime_Ms)
0103 |               & " SD=" & Status'Image,
0104 |               (if Status = SD_Log.OK then INFORMATIONAL else ERROR));
0105 |       end;
0106 | 
0107 |       delay until Clock + Milliseconds (80);
0108 |       Turn_Off (Orange_LED);
0109 | 
0110 |       Next := Next + Period;
0111 |       delay until Next;
0112 |    end loop;
```
