```
File : lightsensor.proto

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
0015 | // CQRobot ambient light sensor
0016 | 
0017 | // Periodic feedback
0018 | 
0019 | message Light {
0020 |     required Timestamp ts = 10;
0021 |     required uint32 ch0 = 11;
0022 |     required uint32 ch1 = 12 ;
0023 |     required double lux = 13;                       // lux value
0024 |     required double luxir = 14;                     // IR ratio
0025 | }
0026 | 
0027 | // Incoming message from host
0028 | message LightConfig {
0029 |     required uint32 gain = 15 ;                     // (Low,Medium,High,Max)
0030 |     required uint32 integtime = 16 ;                // Milliseconds 100..600
0031 | }
0032 | 
```
