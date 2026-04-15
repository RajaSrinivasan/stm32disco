```{.ada .bg-beige #lst-patterns lst-cap="Main Loop of interactions"}

File : cli.adb

0014 | 
0015 | with terminal;                           -- fundamental operations are abstracted in this package
0016 | 
0017 | procedure cli is
0018 | begin
0019 |    loop
0020 |       declare
0021 |          Req : String := terminal.Receive;
0022 |       begin
0023 |          cmd.Execute( Req );
0024 |       end ;
0025 |    end loop ;
```
