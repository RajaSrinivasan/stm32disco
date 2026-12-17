```{.ada .bg-beige #lst-patterns lst-cap="Initialization for the sdcard"}
File : sd_spi.adb

0311 |    procedure Initialize (This : in out SD_Card;
0312 |                          cs : access stm32.gpio.gpio_point ; 
0313 |                          Status : out SD_Status) is
0314 |       R1      : UInt8;
0315 |       OCR     : UInt32;
0316 |       Version : Natural := 2;
0317 |       Arg     : UInt32;
0318 |    begin
0319 | 
0320 |       This.Chip_Select := cs ;
0321 |       This.Ready      := False;
0322 |       This.Block_Addr := False;
0323 |       This.Blocks     := 0;
0324 | 
0325 |       --  Start (or return) at the slow init rate.
0326 | 
0327 |       toolkit.spi.Set_Prescaler (BRP_128);
0328 | 
0329 |       toolkit.spi.Initialize_cs(cs);
0330 |       toolkit.spi.Deselect_Device( This.Chip_Select.all );
0331 | 
0332 |       Delay_Ms (2);
0333 |       Delay_Ms (250);
0334 |       --  At least 74 clocks with CS high and DI held high (0xFF).
0335 |       Dummy_Clocks (10);
0336 | 

...skipped...

0412 |          end loop;
0413 | 
0414 |          if not Ready then
0415 |             Status := Timeout;
0416 |             This.Last := Status;
0417 |             return;
0418 |          end if;
0419 |       end;
0420 | 
0421 |       R1 := Send_Command (This,CMD58, 0);
0422 |       if R1 = 16#FF# then
0423 |          Release_Bus(This);
0424 |          Status := Timeout;
0425 |          This.Last := Status;
0426 |          return;
0427 |       elsif R1 /= 0 then
0428 |          Release_Bus(This);
0429 |          Status := R1_To_Status (R1);
0430 |          This.Last := Status;
0431 |          return;
0432 |       end if;
0433 | 
0434 |       OCR := Read_UInt32;
0435 |       Release_Bus(This);
0436 | 
0437 |       --  CCS is bit 30 of OCR; set means SDHC/SDXC block addressing.
0438 |       This.Block_Addr := Version = 2 and then (OCR and HCS_Arg) /= 0;
0439 | 
0440 |       if not This.Block_Addr then
0441 |          R1 := Send_Command (This,CMD16, 512);
0442 |          Release_Bus(This);
0443 |          if R1 /= 0 then
0444 |             Status := R1_To_Status (R1);
0445 |             This.Last := Status;
0446 |             return;
0447 |          end if;
0448 |       end if;
0449 | 
0450 |       This.Ready := True;
0451 |       Read_CSD (This);
0452 | 
0453 |       --  Raise the bus clock now that the card is in transfer state.
0454 | 
0455 |       toolkit.spi.Set_Prescaler (BRP_4);
0456 | 
0457 |       Status := OK;
0458 |       This.Last := Status;
0459 |    end Initialize;
```
