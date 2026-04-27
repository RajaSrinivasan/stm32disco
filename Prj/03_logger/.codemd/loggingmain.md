```{.ada .bg-beige #lst-patterns lst-cap="Simple and boring logging"}
File : logger.adb

0034 |    loop
0035 |       support.logs.Put_Line( "Current time is: " & 
0036 |                              support.rtclsi.Get_Time ) ;
0037 |       delay 2.0 ;
0038 |    end loop ;
```
