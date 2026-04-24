```
File : toolkit.gpr

0002 | with "../../adl/boards/stm32f407_discovery/stm32f407_discovery_full.gpr";
0003 | with "config/toolkit_config.gpr";
0004 | with "../common.gpr" ;
0005 | project Toolkit is
0006 | 
0007 |    for Target use "arm-eabi" ;
0008 |    for Runtime ("Ada") use "embedded-stm32f4" ;
0009 | 
0010 |    for Library_Name use "Toolkit";
0011 |    for Library_Version use Project'Library_Name & ".so." & Toolkit_Config.Crate_Version;
0012 | 
0013 |    type Library_Type_Type is ("relocatable", "static", "static-pic");
0014 |    Library_Type : Library_Type_Type :=
0015 |      external ("TOOLKIT_LIBRARY_TYPE", external ("LIBRARY_TYPE", "static"));
0016 |    for Library_Kind use Library_Type;
```
