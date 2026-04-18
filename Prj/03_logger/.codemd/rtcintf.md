```{.ada .bg-beige #lst-patterns lst-cap="Interface to the RTC calendar and clock"}

File : support-rtclsi.ads

0006 |    type day_name is (Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday );
0007 |    pragma Ordered( day_name );
0008 | 
0009 |    procedure Set_Date (Year, Month, Day, Weekday : UInt8) ;
0010 |    procedure Set_Time (Hour, Minute, Second : UInt8) ;
0011 |    procedure Get_Time (Hour, Minute, Second : out UInt8) ;
0012 |    procedure Get_Date (Year, Month, Day, Weekday : out UInt8);
0013 |    function Get_Day( weekday : UInt8 ) return String ;
0014 |    function Get_Date return String ;
0015 |    function Get_Time return String ;
0016 |    function TodayName return String ;
```
