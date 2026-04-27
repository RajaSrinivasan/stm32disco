```{.ada .bg-beige #lst-patterns lst-cap="Basic environment"}
File : blinker.adb

0002 | --   The packages referenced here are part of the Ada Driver Library. 
0003 | --   Only the STM32 relevant packages will be pulled in by the build system 
0004 | --   though the library itself is quite large and 
0005 | --   supports quite a few microcontroller families. 
0006 | with STM32.Board;  
0007 | with STM32.GPIO; 
0008 | with STM32.Device;
```
