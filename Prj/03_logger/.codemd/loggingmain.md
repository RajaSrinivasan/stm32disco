```{.ada .bg-beige #lst-patterns lst-cap="Simple and boring logging"}

File : logger.adb

0033 |    loop
0034 |       support.logs.Put_Line( "Current time is: " & support.rtclsi.Get_Time ) ;
0035 |       delay 2.0 ;
0036 |    end loop ;
```
