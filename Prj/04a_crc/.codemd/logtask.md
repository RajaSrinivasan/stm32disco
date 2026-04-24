```{.ada .bg-beige #lst-patterns lst-cap="Task to generate the log text"}
File : toolkit-logs.adb

0101 |    task body Service_Type is
0102 |       msg : Message_Buffers.Message (Physical_Size => 160);  -- arbitrary size
0103 |       ml : message_level_type ;
0104 |       src : Source_Name_Type ;
0105 |    begin
0106 |       loop  
0107 |          Logger.Get( msg , ml , src);
0108 |          Put_Line( rtclsi.Get_Time & " " & Image(ml) & " [" & src & "] : " & msg.Content );
0109 |       end loop ;
0110 |    end Service_Type;
```
