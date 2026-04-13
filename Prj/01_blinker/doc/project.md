```{.ada .bg-beige #lst-patterns lst-cap="Project File for Blinker applications"}

File : blinker.gpr

0002 | with "../../adl/boards/stm32f407_discovery/stm32f407_discovery_full.gpr";
0003 | with "../common.gpr" ;
0004 | 
0005 | with "config/blinker_config.gpr";
0006 | project Blinker is
0007 | 
0008 |    for Target use "arm-eabi" ;
0009 |    for Runtime ("Ada") use "embedded-stm32f4" ;
```
