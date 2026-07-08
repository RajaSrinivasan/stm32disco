```{.ada .bg-beige #lst-patterns lst-cap="Report ticker value"}
File : cb.adb

0025 |       loop
0026 |          delay 1.0;
0027 |          if oldcounter /= LED_Toggle_Count then
0028 |             oldcounter := LED_Toggle_Count;
0029 |             toolkit.logs.logger.Put_Line
0030 |               ("Ticker " & oldcounter'Image, source => myname);
0031 |          end if;
0032 |       end loop;
```
