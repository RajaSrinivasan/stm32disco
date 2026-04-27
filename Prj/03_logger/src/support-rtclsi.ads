with HAL; use HAL;
package support.rtclsi is
   pragma Elaborate_Body(support.rtclsi) ;

   -- codemd: begin segment=rtcintf caption="Interface to the RTC calendar and clock"
   type day_name is (Monday, Tuesday, Wednesday, Thursday, Friday, 
                     Saturday, Sunday );
   pragma Ordered( day_name );

   procedure Set_Date (Year, Month, Day, Weekday : UInt8) ;
   procedure Set_Time (Hour, Minute, Second : UInt8) ;
   procedure Get_Time (Hour, Minute, Second : out UInt8) ;
   procedure Get_Date (Year, Month, Day, Weekday : out UInt8);
   function Get_Day( weekday : UInt8 ) return String ;
   function Get_Date return String ;
   function Get_Time return String ;
   function TodayName return String ;
   -- codemd: end
private
   procedure  Initialize ;
end support.rtclsi ;