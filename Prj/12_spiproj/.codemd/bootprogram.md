```{.ada .bg-beige #lst-patterns lst-cap="Bootloader: erase, program, verify"}
File : bootloader.adb

0367 |    --  The file is valid and flash does not already hold it. Erasing from
0368 |    --  here destroys the old application. Failures halt and keep the file.
0369 |    HW.Orange (True);
0370 |    Emit ("INFO", "erase");
0371 |    FlashProg.Erase (FlashProg.App_Origin, Payload, FStat);
0372 |    if FStat /= FlashProg.OK then
0373 |       Emit ("ERR", "erase_failed");
0374 |       Halt;
0375 |    end if;
0376 | 
0377 |    Emit ("INFO", "program");
0378 |    FlashProg.Begin_Program (FStat);
0379 |    if FStat /= FlashProg.OK then
0380 |       Emit ("ERR", "program_failed");
0381 |       Halt;
0382 |    end if;
0383 | 
0384 |    FAT.Rewind;
0385 |    declare
0386 |       Skip  : Bytes.Arr (0 .. 31);
0387 |       Chunk : Bytes.Arr (1 .. 512);
0388 |       Off   : Unsigned_32 := 0;
0389 |       Left  : Unsigned_32 := Payload;
0390 |       Want  : Natural;
0391 |    begin
0392 |       FAT.Read (Skip, Got, OK);
0393 |       if not OK or else Got /= 32 then
0394 |          FlashProg.End_Program;
0395 |          Emit ("ERR", "program_failed");
0396 |          Halt;
0397 |       end if;
0398 |       while Left > 0 loop
0399 |          Want := 512;
0400 |          if Unsigned_32 (Want) > Left then
0401 |             Want := Natural (Left);
0402 |          end if;
0403 |          FAT.Read (Chunk (1 .. Want), Got, OK);
0404 |          if not OK or else Got /= Want then
0405 |             FlashProg.End_Program;
0406 |             Emit ("ERR", "program_failed");
0407 |             Halt;
0408 |          end if;
0409 |          FlashProg.Program (FlashProg.App_Origin + Off, Chunk (1 .. Want), FStat);
0410 |          if FStat /= FlashProg.OK then
0411 |             FlashProg.End_Program;
0412 |             Emit ("ERR", "program_failed");
0413 |             Halt;
0414 |          end if;
0415 |          Off := Off + Unsigned_32 (Want);
0416 |          Left := Left - Unsigned_32 (Want);
0417 |       end loop;
0418 |    end;
0419 |    FlashProg.End_Program;
0420 | 
0421 |    Seen := Inspect (Payload);
0422 |    if Seen.IO or else not Seen.Match or else Seen.CRC /= P_CRC then
0423 |       Emit ("ERR", "verify_failed");
0424 |       Halt;
0425 |    end if;
0426 |    Emit ("INFO", "verify_ok");
```
