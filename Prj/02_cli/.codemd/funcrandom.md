```{.ada .bg-beige #lst-patterns lst-cap="Use the hardware RNG from STM32"}

File : support-rng.adb

0004 |    function Random return Interfaces.Unsigned_32 is 
0005 |    begin
0006 |       return Interfaces.Unsigned_32(STM32.RNG.Interrupts.Random) ;
0007 |    end Random ;
```
