```{.ada .bg-beige #lst-patterns lst-cap="Task to generate the log text"}
File : toolkit-logs.adb

0101 |    task body Service_Type is
0102 |       msg : Message_Buffers.Message (Physical_Size => 160);  -- arbitrary size
0103 |       ml : message_level_type ;
0104 |       src : Source_Name_Type ;
0105 |    begin
0106 |       loop  
0107 |          Logger.Get( msg , ml , src);
0108 |          Put_Line( rtclsi.Get_Time & " " 
0109 |                  & Image(ml) 
0110 |                  & " [" & src & "] : " 
0111 |                  & msg.Content );
0112 |       end loop ;
0113 |    end Service_Type;
```
