with HAL; use HAL;
package support.rtclsi is
    procedure Initialize ;
    procedure Set_Date (Year, Month, Day, Weekday : UInt8) ;
    procedure Set_Time (Hour, Minute, Second : UInt8) ;
    procedure Get_Time (Hour, Minute, Second : out UInt8) ;
    procedure Get_Date (Year, Month, Day, Weekday : out UInt8);
    function Get_Day( weekday : UInt8 ) return String ;
end support.rtclsi ;