```{.ada .bg-beige #lst-patterns lst-cap="Watchdog interface"}
File : toolkit-watchdog.ads

0048 |    procedure Bark (Name : String := "");
0049 |    --  "I am healthy". Call at 10 Hz from every task to be watched.
0050 |    --  The first call enrols the calling task. Name (first 6 characters) is
0051 |    --  used in the logs; it is taken from the first call only. Without a
0052 |    --  name the task is logged as taskNN.
0053 | 
0054 |    procedure Retire;
0055 |    --  The calling task stops being watched (a planned stop, not a fault).
0056 | 
0057 |    procedure Enable_Hardware_Reset (After : Duration := 5.0);
0058 |    --  Off by default. When enabled, a fired watchdog keeps logging and
0059 |    --  blinking for After seconds and then starts the hardware IWDG
0060 |    --  (about 100 ms timeout) without refreshing it, so the MCU resets.
0061 |    --  The IWDG cannot be stopped once started, which is why it is only
0062 |    --  started after the software watchdog has fired.
0063 | 
0064 |    function Fired return Boolean;
0065 |    function Total_Misses return Natural;
0066 |    function Enrolled_Count return Natural;
```
