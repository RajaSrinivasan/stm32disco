```
File : crc.gpr

0002 | with "../00_toolkit/toolkit.gpr";
0003 | with "config/crc_config.gpr";
0004 | with "../common.gpr" ;
0005 | 
0006 | project Crc is
0007 | 
0008 |    for Target use "arm-eabi" ;
0009 |    for Runtime ("Ada") use "embedded-stm32f4" ;
```
