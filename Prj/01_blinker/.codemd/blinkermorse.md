```{.ada .bg-beige #lst-patterns lst-cap="Potential application"}

File : blinker_morse.adb

0007 | procedure Blinker_morse is
0008 |    message : constant String := "A" ;
0009 | begin
0010 |    status.Initialize( status.LED );
0011 |    for c of message loop
0012 |       Morsecode.Generate (c, status.LED);
0013 |    end loop;
0014 | end Blinker_morse ;
```
