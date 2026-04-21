```{.ada .bg-beige #lst-patterns lst-cap="Convert cli to a task"}
File : support-services.adb

0009 |    task body cli_Service_Type is
0010 |    begin
0011 |       loop
0012 |          declare
0013 |             Req : String := Receive;
0014 |          begin
0015 |             cmd.Execute( Req );
0016 |          end ;
0017 |       end loop ;
0018 |    end cli_Service_Type;
```
