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
0381 | 
0382 |             R1 := Send_Command (This,ACMD41, Arg);
0383 |             Release_Bus(This);
0384 |             if R1 = 0 then
0385 |                Ready := True;
0386 |                exit;
0387 |             elsif R1 = 16#FF# then
0388 |                Status := Timeout;
0389 |                This.Last := Status;
0390 |                return;
0391 |             elsif (R1 and R1_Illegal_Command) /= 0 then
0392 |                Status := Unsupported_Card;
0393 |                This.Last := Status;
0394 |                return;
0395 |             end if;
0396 |             Delay_Ms (10);
0397 |          end loop;
0398 | 
0399 |          if not Ready then
0400 |             Status := Timeout;
0401 |             This.Last := Status;
0402 |             return;
0403 |          end if;
0404 |       end;
0405 | 
0406 |       R1 := Send_Command (This,CMD58, 0);
0407 |       if R1 = 16#FF# then
0408 |          Release_Bus(This);
0409 |          Status := Timeout;
0410 |          This.Last := Status;
0411 |          return;
0412 |       elsif R1 /= 0 then
0413 |          Release_Bus(This);
0414 |          Status := R1_To_Status (R1);
0415 |          This.Last := Status;
0416 |          return;
0417 |       end if;
0418 | 
0419 |       OCR := Read_UInt32;
0420 |       Release_Bus(This);
0421 | 
0422 |       --  CCS is bit 30 of OCR; set means SDHC/SDXC block addressing.
0423 |       This.Block_Addr := Version = 2 and then (OCR and HCS_Arg) /= 0;
0424 | 
0425 |       if not This.Block_Addr then
0426 |          R1 := Send_Command (This,CMD16, 512);
0427 |          Release_Bus(This);
0428 |          if R1 /= 0 then
0429 |             Status := R1_To_Status (R1);
0430 |             This.Last := Status;
0431 |             return;
0432 |          end if;
0433 |       end if;
0434 | 
0435 |       This.Ready := True;
0436 |       Read_CSD (This);
0437 | 
0438 |       --  Raise the bus clock now that the card is in transfer state.
0439 | 
0440 |       toolkit.spi.Set_Prescaler (BRP_4);
0441 | 
0442 |       Status := OK;
0443 |       This.Last := Status;
0444 |    end Initialize;
```
