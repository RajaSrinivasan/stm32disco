```{.ada .bg-beige #lst-patterns lst-cap="Watchdog parameters"}
File : toolkit-watchdog.ads

0037 |    Bark_Period : constant Ada.Real_Time.Time_Span :=
0038 |      Ada.Real_Time.Milliseconds (100);                 --  10 Hz
0039 |    Grace       : constant Ada.Real_Time.Time_Span :=
0040 |      Ada.Real_Time.Milliseconds (50);                  --  jitter allowance
0041 |    Miss_Limit  : constant := 5;    --  total misses, all tasks, to fire
0042 |    Max_Tasks   : constant := 8;    --  enrolment table size
0043 |    Blink_Half_Period : constant Ada.Real_Time.Time_Span :=
0044 |      Ada.Real_Time.Milliseconds (125);                 --  Orange LED, 4 Hz
```
