```
File : blog.proto

0002 | syntax = "proto2";
0003 | 
0004 | message SensorsOnBoard {
0005 |     required int32 Vbat = 1 ;       // raw digitized value
0006 |     required int32 Temp = 2 ;
0007 |     required double Vbatf = 3 ;     // converted into voltage
0008 |     required double Tempf = 4 ;
0009 | }
0010 | 
0011 | message AnalogInput {
0012 |     required int32 Raw = 5 ;       // raw digitized value
0013 |     required double Voltage = 6 ;  // converted into voltage
0014 | }
```
