```{.ada .bg-beige #lst-patterns lst-cap="Application usage of the library"}
File : crc.adb

0008 | with hex ;
0009 | with toolkit.led ;
0010 | pragma Elaborate( toolkit.led ) ;
0011 | 
0012 | with toolkit.services; 
0013 | pragma Elaborate( toolkit.services ) ;
0014 | 
0015 | with toolkit.rtclsi ;
0016 | with toolkit.logs ;
0017 | with toolkit.crc ;
```
