```
File : weather.proto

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
0015 | // BME280 weather sample. Values are scaled integers so the micro never
0016 | // formats or packs floating point. They are the same columns as WEATHER.CSV.
0017 | 
0018 | message Weather {
0019 |     required Timestamp ts = 10;                     // RTC time of the sample
0020 |     required uint32 sample = 11;                    // sample number, from 1
0021 |     required uint32 seconds = 12;                   // seconds since start
0022 |     required sint32 temp_c100 = 13;                 // temperature, 0.01 degC
0023 |     required uint32 pressure_pa = 14;               // pressure, Pa
0024 |     required uint32 humidity_p100 = 15;             // humidity, 0.01 %RH
0025 |     required bool sd_ok = 16;                       // row also on the SD card
0026 | }
0027 | 
```
