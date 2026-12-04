```{.ada .bg-beige #lst-patterns lst-cap="Bootloader: validate the whole file before erasing"}
File : bootloader.adb

0294 |    if Hdr (0 .. 3) /= (Character'Pos ('S'), Character'Pos ('P'),
0295 |                        Character'Pos ('B'), Character'Pos ('1'))
0296 |    then
0297 |       Emit ("ERR", "bootstrap_bad_magic");
0298 |       Start_Application;
0299 |    end if;
0300 | 
0301 |    if Word_Of (Hdr, 4) /= 32
0302 |      or else Word_Of (Hdr, 24) /= 0
0303 |      or else Word_Of (Hdr, 28) /= 0
0304 |      or else H_CRC /= Word_Of (Hdr, 20)
0305 |    then
0306 |       Emit ("ERR", "bootstrap_bad_header");
0307 |       Start_Application;
0308 |    end if;
0309 | 
0310 |    Load_At := Word_Of (Hdr, 12);
0311 |    Payload := Word_Of (Hdr, 8);
0312 |    P_CRC := Word_Of (Hdr, 16);
0313 | 
0314 |    if Load_At /= FlashProg.App_Origin then
0315 |       Emit ("ERR", "bootstrap_bad_address");
0316 |       Start_Application;
0317 |    end if;
0318 |    if Payload < 8 or else Payload > FlashProg.App_Length
0319 |      or else FAT.Size /= 32 + Payload
0320 |    then
0321 |       Emit ("ERR", "bootstrap_bad_length");
0322 |       Start_Application;
0323 |    end if;
0324 | 
0325 |    Seen := Inspect (Payload);
0326 |    if Seen.IO then
0327 |       Emit ("ERR", "bootstrap_io");
0328 |       Start_Application;
0329 |    end if;
0330 |    if Seen.CRC /= P_CRC then
0331 |       Emit ("ERR", "bootstrap_bad_crc");
0332 |       Start_Application;
0333 |    end if;
0334 | 
0335 |    declare
0336 |       Target : constant Unsigned_32 := Seen.Reset and 16#FFFF_FFFE#;
0337 |    begin
0338 |       if Seen.SP < 16#2000_0008# or else Seen.SP > 16#2002_0000#
0339 |         or else Seen.SP mod 8 /= 0 or else Seen.Reset mod 2 = 0
0340 |         or else Target < FlashProg.App_Origin
0341 |         or else Target >= FlashProg.App_Origin + Payload
0342 |       then
0343 |          Emit ("ERR", "bootstrap_bad_vector");
0344 |          Start_Application;
0345 |       end if;
0346 |    end;
```
