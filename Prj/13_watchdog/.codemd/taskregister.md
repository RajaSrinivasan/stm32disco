```{.ada .bg-beige #lst-patterns lst-cap="Registration by a task"}
File : toolkit-watchdog.adb

0201 |    procedure Bark (Name : String := "") is
0202 |       Result : Bark_Result;
0203 |       Index  : Slot_Count;
0204 |    begin
0205 |       Registry.Bark (ATI.Current_Task, Name, Clock, Result, Index);

...skipped...

0222 |    end Bark;
```
