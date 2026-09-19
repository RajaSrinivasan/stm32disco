```
File : temp.proto

0002 | syntax = "proto2";
0003 | 
0004 | message Timestamp {
0005 |     required uint32 yy = 1 ;
0006 |     required uint32 mm = 2 ;
0007 |     required uint32 dd = 3 ;
0008 | 
0009 |     required uint32 hh = 4 ;
0010 |     required uint32 min = 5 ;
0011 |     required uint32 ss = 6 ;
0012 | 
0013 | }
0014 | 
0015 | message Temperature {
0016 |     required Timestamp ts = 7 ;
0017 |     required float value = 8 ; 
0018 | }
0019 | 
```
