```{.ada .bg-beige #lst-patterns lst-cap="API to pack values into the buffer"}
File : getset.ads

0019 |    function SetSensorsOnBoard(buffer: System.Address ; 
0020 |                               buflen : Int ; 
0021 |                               vbat : Int ;
0022 |                               temp : Int ;
0023 |                               vbatf : Interfaces.C.double ;
0024 |                               tempf : Interfaces.C.double )                              
0025 |                            return int
0026 |    with Import => True , Convention => C , External_name => "SetSensorsOnBoard";
0027 | 
0028 |    function GetSensorsOnBoard(buffer: System.Address ; 
0029 |                               buflen : Int ; 
0030 |                               vbat : out Int ;
0031 |                               temp : out Int ;
0032 |                               vbatf : out Interfaces.C.double ;
0033 |                               tempf : out Interfaces.C.double )                              
0034 |                            return int
0035 |    with Import => True , Convention => C , External_name => "GetSensorsOnBoard";
```
