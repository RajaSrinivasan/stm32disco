```{.ada .bg-beige #lst-patterns lst-cap="BlockHex"}
File : hex.adb

0087 |    function Image (binptr : System.Address; Length : Integer) return String is
0088 |       -- use Interfaces;
0089 |       img    : String (1 .. 2 * Length);
0090 |       bytes  : array (1 .. Length) of Interfaces.Unsigned_8;
0091 |       for bytes'Address use binptr;
0092 |       hexstr : String (1 .. 2);
0093 |    begin
0094 |       for binptr in 1 .. Length loop
0095 |          hexstr := Image (bytes (binptr));
0096 |          img (2 * (binptr - 1) + 1 .. 2 * (binptr - 1) + 2) := hexstr;
0097 |       end loop;
0098 |       return img;
0099 |    end Image;
```
