```{.ada .bg-beige #lst-patterns lst-cap="BinHex"}
File : hex.adb

0057 |    function Image (bin : Interfaces.Unsigned_8) return String is
0058 |       use Interfaces;
0059 |       img     : string(1..2);
0060 |       Lnibble : constant Interfaces.Unsigned_8 := bin and 16#0f#;
0061 |       Hnibble : constant Interfaces.Unsigned_8 :=
0062 |         Interfaces.Shift_Right (bin and 16#f0#, 4);
0063 |    begin
0064 |       img (1) := Nibble_Hex (Integer (Hnibble) + 1);
0065 |       img (2) := Nibble_Hex (Integer (Lnibble) + 1);
0066 |       return img;
0067 |    end Image;
```
