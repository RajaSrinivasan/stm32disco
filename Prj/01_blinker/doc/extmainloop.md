```{.ada .bg-beige #lst-patterns lst-cap="Primary loop with external LED"}

File : blinker_ext.adb

0012 |    status.Initialize( status.LED );
0013 |    loop
0014 |       delay 0.5;
0015 |       status.Toggle ( status.LED );
0016 |    end loop;
```
