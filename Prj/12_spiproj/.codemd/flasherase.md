```{.ada .bg-beige #lst-patterns lst-cap="Erase only application sectors"}
File : flashprog.adb

0162 |    procedure Erase
0163 |      (From    : Unsigned_32;
0164 |       Length  : Unsigned_32;
0165 |       Outcome : out Status)
0166 |    is
0167 |       To : Unsigned_32;
0168 |    begin
0169 |       Outcome := OK;
0170 |       if not In_App (From, Length) then
0171 |          Outcome := Rejected;
0172 |          return;
0173 |       end if;
0174 |       To := From + Length;
0175 |       for S of Sectors loop
0176 |          if Overlaps (S.Start, S.Size, From, To)
0177 |            and then Hits_Boot (S.Start, S.Size)
0178 |          then
0179 |             Outcome := Rejected;
0180 |             return;
0181 |          end if;
0182 |       end loop;
0183 | 
0184 |       Clear_Status;
```
