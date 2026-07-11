with stm32.Timers;
with stm32.Device;

package toolkit.timers is
   -- codemd: begin segment=basictimer caption="Basic Timers"

   -- Following provide a very basic timer on the STM32F4 Discovery board
   -- Timerclock: 84 MHz
   -- 16 bit Prescaler and Reload Counters
   basic_1 : constant access stm32.timers.Timer := stm32.Device.Timer_6'access;
   basic_2 : constant access stm32.timers.Timer := stm32.Device.Timer_7'access;

   type UserCallback is access procedure (timerno : Integer);

   -- Some combination of Prescaler and the Counter can result in
   -- different cadences
   type cadence_type is (One_Hz, One_Fourth_Hz);

   procedure SetupBasic
     (tmr     : access stm32.timers.Timer;
      cb      : UserCallback;
      cadence : cadence_type := One_Hz);
      
   -- codemd: end
end toolkit.timers;
