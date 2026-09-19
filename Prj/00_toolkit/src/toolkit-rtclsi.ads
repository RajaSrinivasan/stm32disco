with HAL; use HAL;

package toolkit.rtclsi is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;

   type day_name is
     (Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday);
   pragma Ordered (day_name);

   procedure Set_Date (Year, Month, Day, Weekday : UInt8);
   procedure Set_Time (Hour, Minute, Second : UInt8);
   procedure Get_Time (Hour, Minute, Second : out UInt8);
   procedure Get_Date (Year, Month, Day, Weekday : out UInt8);
   function Get_Day (weekday : UInt8) return String;
   function Get_Date return String;
   function Get_Time return String;
   function TodayName return String;
private
   procedure Initialize;
end toolkit.rtclsi;
