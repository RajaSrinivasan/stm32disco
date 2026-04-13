```{.ada .bg-beige #lst-patterns lst-cap="Project File for Blinker applications"}

File : blinker.gpr

0002 | with "../../adl/boards/stm32f407_discovery/stm32f407_discovery_full.gpr";
0003 | with "../common.gpr" ;
0004 | with "config/blinker_config.gpr";
0005 | 
0006 | project Blinker is
0007 | 
0008 |    for Target use "arm-eabi" ;
0009 |    for Runtime ("Ada") use "embedded-stm32f4" ;
0010 | 
0011 |    for Source_Dirs use ("src/", "config/");
0012 |    for Object_Dir use "obj/" & Blinker_Config.Build_Profile;
0013 |    for Create_Missing_Dirs use "True";
0014 |    for Exec_Dir use "bin";
0015 |    for Main use ("blinker.adb" , "blinker_ext.adb" , "blinker_morse.adb") ;
0016 |    package Compiler is
0017 |       for Default_Switches ("Ada") use common.Compiler_Switches ; 
0018 |    end Compiler;
```
