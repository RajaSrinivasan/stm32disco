```{.ada .bg-beige #lst-patterns lst-cap="The monitor task"}
File : toolkit-watchdog.adb

0245 |    --  Above every ordinary task so that a busy task cannot starve the
0246 |    --  check; below the logger's ceiling (System.Priority'Last).
0247 |    task Monitor with Priority => System.Priority'Last - 1;
0248 | 
0249 |    task body Monitor is
0250 |       Next   : Time := Clock;
0251 |       Report : Check_Report;
0252 |    begin
0253 |       Log ("armed: bark every 100 ms (10 Hz), fires at"
0254 |            & Natural'Image (Miss_Limit) & " missed barks in total");
0255 |       loop
0256 |          Next := Next + Bark_Period;
0257 |          delay until Next;
0258 |          Registry.Check (Clock, Report);
0259 |          for I in Slot_Index loop
0260 |             if Report.Missed (I) then
0261 |                declare
0262 |                   S : constant Slot_Type := Registry.Slot (I);
0263 |                begin
0264 |                   Log ("missed bark " & S.Name & " misses " & Img (S.Misses)
0265 |                        & " total " & Img (Report.Total) & "/"
0266 |                        & Img (Miss_Limit), toolkit.logs.WARNING);
0267 |                end;
0268 |             end if;
0269 |          end loop;
0270 |          exit when Report.Just_Fired;
0271 |       end loop;

...skipped...

0289 |       declare
0290 |          Fired_At    : constant Time := Clock;
0291 |          Reset_Armed : Boolean := False;
0292 |       begin
0293 |          Next := Fired_At;
0294 |          loop
0295 |             STM32.Board.Toggle (STM32.Board.Orange_LED);
0296 |             if Registry.Reset_Enabled and then not Reset_Armed
0297 |               and then Clock - Fired_At >= To_Time_Span (Registry.Reset_After)
0298 |             then
0299 |                Log ("starting IWDG: hardware reset in about 100 ms",
0300 |                     toolkit.logs.CRITICAL);
0301 |                STM32.IWDG.Initialize_Watchdog (STM32.IWDG.Divider_32, 100);
0302 |                STM32.IWDG.Start_Watchdog;
0303 |                Reset_Armed := True;
0304 |             end if;
0305 |             Next := Next + Blink_Half_Period;
0306 |             delay until Next;
0307 |          end loop;
0308 |       end;
0309 | 
0310 |    end Monitor;
```
