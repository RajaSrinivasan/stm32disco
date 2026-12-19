```{.ada .bg-beige #lst-patterns lst-cap="Shared watchdog state"}
File : toolkit-watchdog.adb

0062 |    protected Registry
0063 |      with Priority => System.Priority'Last
0064 |    is
0065 |       procedure Bark
0066 |         (Id     : ATI.Task_Id;
0067 |          Name   : String;
0068 |          Now    : Time;
0069 |          Result : out Bark_Result;
0070 |          Index  : out Slot_Count);
0071 |       procedure Retire (Id : ATI.Task_Id; Index : out Slot_Count);
0072 |       procedure Check (Now : Time; Report : out Check_Report);
0073 |       procedure Set_Reset (After : Duration);
0074 |       function Slot (I : Slot_Index) return Slot_Type;
0075 |       function Has_Fired return Boolean;
0076 |       function Total return Natural;
0077 |       function Count return Slot_Count;
0078 |       function Reset_Enabled return Boolean;
0079 |       function Reset_After return Duration;
0080 |    private
0081 |       Slots         : Slot_Array;
0082 |       Misses        : Natural := 0;
0083 |       Fired_Latch   : Boolean := False;
0084 |       Enrolled      : Slot_Count := 0;
0085 |       Full_Reported : Boolean := False;
0086 |       HW_Reset      : Boolean := False;
0087 |       HW_Delay      : Duration := 5.0;
0088 |    end Registry;
```
