```{.ada .bg-beige #lst-patterns lst-cap="Counting missed barks"}
File : toolkit-watchdog.adb

0158 |       procedure Check (Now : Time; Report : out Check_Report) is
0159 |       begin
0160 |          Report := (Missed => (others => False), Total => Misses,
0161 |                     Just_Fired => False);
0162 |          if Fired_Latch then
0163 |             return;
0164 |          end if;
0165 |          for I in Slot_Index loop
0166 |             if Slots (I).Used
0167 |               and then Now - Slots (I).Last_Bark > Bark_Period + Grace
0168 |             then
0169 |                --  One expected bark did not arrive. Move the expectation
0170 |                --  on by one period so a silent task costs one miss per
0171 |                --  100 ms, not one miss per check.
0172 |                Slots (I).Last_Bark := Slots (I).Last_Bark + Bark_Period;
0173 |                Slots (I).Misses := Slots (I).Misses + 1;
0174 |                Misses := Misses + 1;
0175 |                Report.Missed (I) := True;
0176 |             end if;
0177 |          end loop;
0178 |          Report.Total := Misses;
0179 |          if Misses >= Miss_Limit then
0180 |             Fired_Latch := True;
0181 |             Report.Just_Fired := True;
0182 |          end if;
0183 |       end Check;
```
