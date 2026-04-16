```{.ada .bg-beige #lst-patterns lst-cap="Generate the next random number"}

File : cmd.adb

0115 |    procedure Random is 
0116 |    begin
0117 |       New_Line ;
0118 |       terminal.Send("Next : " ) ;
0119 |       terminal.Send( support.rng.Random'Image ) ;
0120 |       New_Line ;   
0121 |    end Random ;
```
