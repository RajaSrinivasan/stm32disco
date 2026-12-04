```{.ada .bg-beige #lst-patterns lst-cap="Sample, store and send"}
File : weather.adb

0144 |    loop
0145 |       Sample := Sample + 1;
0146 |       declare
0147 |          --  Temperature first: it refreshes the T_Fine value that the
0148 |          --  pressure and humidity compensation use. Ada does not fix the
0149 |          --  evaluation order of actual parameters, so read them in turn.
0150 |          T : constant Temperature := Get_Temperature (Sensor);
0151 |          P : constant Pressure    := Get_Pressure (Sensor);
0152 |          H : constant Humidity    := Get_Humidity (Sensor);
0153 |          R : constant Reading :=
0154 |            To_Reading
0155 |              (Sample  => Sample,
0156 |               Seconds => Natural ((Clock - Start) / Seconds (1)),
0157 |               T       => T,
0158 |               P       => P,
0159 |               H       => H);
0160 |       begin
0161 |          if SD_Log.Ready then
0162 |             SD_Log.Append (CSV_Header, CSV_Row (R), SD_Status);
0163 |             if SD_Status = SD_Log.OK then
0164 |                Turn_Off (Red_LED);
0165 |                Turn_On (Orange_LED);
0166 |             else
0167 |                Turn_On (Red_LED);
0168 |             end if;
0169 |          end if;
0170 | 
0171 |          Log ("Sample " & Trimmed (R.Sample)
0172 |               & " T=" & Fixed_2 (R.Temp_C100)
0173 |               & "C P=" & Trimmed (R.Pressure_Pa)
0174 |               & "Pa H=" & Fixed_2 (R.Humidity_P100)
0175 |               & "% SD=" & SD_Status'Image,
0176 |               (if SD_Status = SD_Log.OK or else not SD_Log.Ready
0177 |                then INFORMATIONAL else ERROR));
0178 | 
0179 |          Send_Record (R, SD_Ok => SD_Status = SD_Log.OK);
0180 |       end;
0181 | 
0182 |       delay until Clock + Milliseconds (80);
0183 |       Turn_Off (Orange_LED);
0184 | 
0185 |       Next := Next + Period;
0186 |       delay until Next;
0187 |    end loop;
```
