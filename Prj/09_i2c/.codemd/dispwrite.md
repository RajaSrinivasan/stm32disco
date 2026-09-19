```{.ada .bg-beige #lst-patterns lst-cap="Write a string to the display"}
File : ht16k33_alpha.adb

0231 |    procedure Write_String (This : in out HT16K33_Display; S : String) is
0232 |    begin
0233 |       for D in 0 .. 3 loop
0234 |          This.RAM (D * 2)     := 0;
0235 |          This.RAM (D * 2 + 1) := 0;
0236 |       end loop;
0237 | 
0238 |       for I in S'Range loop
0239 |          exit when I - S'First > 3;
0240 |          Illuminate_Char (This, I - S'First, S (I));
0241 |       end loop;
0242 |    end Write_String;
```
