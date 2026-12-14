```{.ada .bg-beige #lst-patterns lst-cap="Commands to the sdcard"}
File : sd_spi.adb

0023 |    CMD0   : constant UInt8 := 0;    --  GO_IDLE_STATE: software reset; with CS low, 
0024 |                                     --  puts the card in SPI mode. Expect R1 = 16#01#
0025 |    CMD8   : constant UInt8 := 8;    --  SEND_IF_COND: sends the supply voltage range 
0026 |                                     --  and a check pattern (arg 16#1AA#). R7 reply;
0027 |                                     --  an illegal-command error means a v1 card (SDSC only)
0028 |    CMD9   : constant UInt8 := 9;    --  SEND_CSD: reads the 16-byte Card-Specific Data register
0029 |                                     --   (capacity, block size, timing)
0030 |    CMD16  : constant UInt8 := 16;   --  SET_BLOCKLEN: sets the block length for SDSC (use 512); 
0031 |                                     -- ignored by SDHC/SDXC, which are fixed at 512
0032 |    CMD17  : constant UInt8 := 17;   --  READ_SINGLE_BLOCK: reads one block; wait for 
0033 |                                     --  data token 16#FE#, then 512 bytes + 2 CRC bytes
0034 |    CMD24  : constant UInt8 := 24;   --  WRITE_BLOCK: writes one block; send token 16#FE#, 
0035 |                                     --  512 bytes, 2 CRC bytes,
0036 |                                     --  then data response (and 16#1F#) = 16#05#, 
0037 |                                     --  then wait while busy (MISO low)
0038 |    CMD55  : constant UInt8 := 55;   --  APP_CMD: tells the card the next command is 
0039 |                                     --  an application-specific (ACMD) command
0040 |    CMD58  : constant UInt8 := 58;   --  READ_OCR: reads the OCR register (R3); 
0041 |                                     --  bit 30 (CCS) = 1 means SDHC/SDXC, which uses 
0042 |                                     --  block addressing
0043 |    ACMD41 : constant UInt8 := 41;   --  SD_SEND_OP_COND: send after CMD55 to start initialization. 
0044 |                                     --  Use arg 16#4000_0000# (HCS)
0045 |                                     --  to allow SDHC; repeat until R1 = 16#00# (card leaves idle)
```
