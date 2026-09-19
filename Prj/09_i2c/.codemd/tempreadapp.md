```{.ada .bg-beige #lst-patterns lst-cap="Application usage of temperature"}
File : i2cnet.adb

0059 |       t := stts22h.Read (s) ;
0060 |       tf := toolkit.Convert( centigrade_type( t ) );
0061 |       toolkit.logs.logger.Put_Line
0062 |                     ("STTS22H Status " & s'Image & " value " & t'Image &
0063 |                      " or in deg F " & tf'image  
0064 |                      -- " " & low'Image & " " & high'Image 
0065 |                      ,source => myname);
```
