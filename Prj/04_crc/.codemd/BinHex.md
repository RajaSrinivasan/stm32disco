```{.ada .bg-beige #lst-patterns lst-cap="BinHex"}
File : hex.adb

0079 |    function Image (bin : Interfaces.Unsigned_8) return String is
0080 |       use Interfaces;
0081 |       img     : string(1..2);
0082 |       Lnibble : constant Interfaces.Unsigned_8 := bin and 16#0f#;
0083 |       Hnibble : constant Interfaces.Unsigned_8 :=
0084 |         Interfaces.Shift_Right (bin and 16#f0#, 4);
0085 |    begin
0086 |       img (1) := Nibble_Hex (Integer (Hnibble) + 1);
0087 |       img (2) := Nibble_Hex (Integer (Lnibble) + 1);
0088 |       return img;
0089 |    end Image;
```
