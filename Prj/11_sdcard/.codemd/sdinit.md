```{.ada .bg-beige #lst-patterns lst-cap="Initialization for the sdcard"}
File : sd_spi.adb

0297 |    procedure Initialize (This : in out SD_Card;
0298 |                          cs : access stm32.gpio.gpio_point ; 
0299 |                          Status : out SD_Status) is
0300 |       R1      : UInt8;
0301 |       OCR     : UInt32;
0302 |       Version : Natural := 2;
0303 |       Arg     : UInt32;
0304 |    begin
0305 | 
0306 |       This.Chip_Select := cs ;
0307 |       This.Ready      := False;
0308 |       This.Block_Addr := False;
0309 |       This.Blocks     := 0;
0310 | 
0311 |       --  Start (or return) at the slow init rate.
0312 |       --SPI_Bus
0313 |       toolkit.spi.Set_Prescaler (BRP_128);
0314 |       --SPI_Bus.Deselect_SD;
0315 |       toolkit.spi.Initialize_cs(cs);
0316 |       toolkit.spi.Deselect_Device( This.Chip_Select.all );
0317 | 
0318 |       Delay_Ms (2);
0319 |       Delay_Ms (250);
0320 |       --  At least 74 clocks with CS high and DI held high (0xFF).
0321 |       Dummy_Clocks (10);
0322 | 

...skipped...

0369 |       declare
0370 |          Deadline : constant Time := Clock + Milliseconds (1000);
0371 |          Ready    : Boolean := False;
0372 |       begin
0373 |          while Clock < Deadline loop
0374 |             R1 := Send_Command (This,CMD55, 0);
0375 |             Release_Bus(This);
0376 |             if R1 = 16#FF# then
0377 |                Status := Timeout;
0378 |                This.Last := Status;
0379 |                return;
0380 |             end if;

...skipped...

0398 |          end loop;
0399 | 
0400 |          if not Ready then
0401 |             Status := Timeout;
0402 |             This.Last := Status;
0403 |             return;
0404 |          end if;
0405 |       end;
0406 | 
0407 |       R1 := Send_Command (This,CMD58, 0);
0408 |       if R1 = 16#FF# then
0409 |          Release_Bus(This);
0410 |          Status := Timeout;
0411 |          This.Last := Status;
0412 |          return;
0413 |       elsif R1 /= 0 then
0414 |          Release_Bus(This);
0415 |          Status := R1_To_Status (R1);
0416 |          This.Last := Status;
0417 |          return;
0418 |       end if;
0419 | 
0420 |       OCR := Read_UInt32;
0421 |       Release_Bus(This);
0422 | 
0423 |       --  CCS is bit 30 of OCR; set means SDHC/SDXC block addressing.
0424 |       This.Block_Addr := Version = 2 and then (OCR and HCS_Arg) /= 0;
0425 | 
0426 |       if not This.Block_Addr then
0427 |          R1 := Send_Command (This,CMD16, 512);
0428 |          Release_Bus(This);
0429 |          if R1 /= 0 then
0430 |             Status := R1_To_Status (R1);
0431 |             This.Last := Status;
0432 |             return;
0433 |          end if;
0434 |       end if;
0435 | 
0436 |       This.Ready := True;
0437 |       Read_CSD (This);
0438 | 
0439 |       --  Raise the bus clock now that the card is in transfer state.
0440 | 
0441 |       toolkit.spi.Set_Prescaler (BRP_4);
0442 | 
0443 |       Status := OK;
0444 |       This.Last := Status;
0445 |    end Initialize;
```
