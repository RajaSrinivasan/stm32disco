```{.ada .bg-beige #lst-patterns lst-cap="Access to the port on the supervisory system"}
File : services.adb

0013 |    ttybytesF : GNAT.Serial_Communications.Serial_Port ;
0014 | 
0015 |    procedure Set_Device( devspec : String ) is
0016 |    begin
0017 |       GNAT.Serial_Communications.Open( ttybytesF , GNAT.Serial_Communications.Port_Name(devspec) );
0018 |    end Set_Device ;
```
