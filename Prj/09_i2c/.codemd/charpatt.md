```{.ada .bg-beige #lst-patterns lst-cap="Character to illumination pattern"}
File : ht16k33_alpha.adb

0015 | function Segment_Pattern (Ch : Character) return UInt16 is
0016 | begin
0017 |    case Ch is
0018 |       when '0' => return 2#00000000111111# ; --, // '0'
0019 |       when '1' => return 2#00010000000110# ; -- , // '1'
0020 |       when '2' => return 2#00000101011011# ; -- , // '2'
0021 |       when '3' => return 2#00000101001111# ; --, // '3'
0022 |       when '4' => return 2#00000101100110# ; --, // '4'
0023 |       when '5' => return 2#00000101101101# ; --, // '5'
0024 |       when '6' => return 2#00000101111101# ; --, // '6'
0025 |       when '7' => return 2#01010000000001# ; --, // '7'
0026 |       when '8' => return 2#00000101111111# ; --, // '8'
0027 |       when '9' => return 2#00000101100111# ; --, // '9'
0028 | 
```
