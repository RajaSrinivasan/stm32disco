```{.ada .bg-beige #lst-patterns lst-cap="BlockHex"}
File : hex.adb

0109 |    function Image (binptr : System.Address; Length : Integer) return String is
0110 |       -- use Interfaces;
0111 |       img    : String (1 .. 2 * Length);
0112 |       bytes  : array (1 .. Length) of Interfaces.Unsigned_8;
0113 |       for bytes'Address use binptr;
0114 |       hexstr : String (1 .. 2);
0115 |    begin
0116 |       for binptr in 1 .. Length loop
0117 |          hexstr := Image (bytes (binptr));
0118 |          img (2 * (binptr - 1) + 1 .. 2 * (binptr - 1) + 2) := hexstr;
0119 |       end loop;
0120 |       return img;
0121 |    end Image;
```
