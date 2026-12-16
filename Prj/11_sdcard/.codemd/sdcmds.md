```{.ada .bg-beige #lst-patterns lst-cap="Commands to the sdcard"}
File : sd_spi.adb

0023 |    CMD0   : constant UInt8 := 0;    
0024 |             --  GO_IDLE_STATE: software reset; with CS low, 
0025 |             --  puts the card in SPI mode. Expect R1 = 16#01#
0026 |    CMD8   : constant UInt8 := 8;    
0027 |             --  SEND_IF_COND: sends the supply voltage range 
0028 |             --  and a check pattern (arg 16#1AA#). R7 reply;
0029 |             --  an illegal-command error means a v1 card (SDSC only)

...skipped...

0049 |    CMD58  : constant UInt8 := 58;   
0050 |             --  READ_OCR: reads the OCR register (R3); 
0051 |             --  bit 30 (CCS) = 1 means SDHC/SDXC, which uses 
0052 |             --  block addressing
0053 |    ACMD41 : constant UInt8 := 41;   
0054 |             --  SD_SEND_OP_COND: send after CMD55 to start initialization. 
0055 |             --  Use arg 16#4000_0000# (HCS)
0056 |             --  to allow SDHC; repeat until R1 = 16#00# (card leaves idle)
```
