with stm32.Timers;
with stm32.Device;
with stm32.GPIO;
with stm32.PWM;

package toolkit.timers is
   pragma SPARK_Mode (Off);
   -- codemd: begin segment=basictimer caption="Basic Timers"

   -- Following provide a very basic timer on the STM32F4 Discovery board
   -- Timerclock: 84 MHz
   -- 16 bit Prescaler and Reload Counters
   basic_1 : constant access stm32.timers.Timer := stm32.Device.Timer_6'access;
   basic_2 : constant access stm32.timers.Timer := stm32.Device.Timer_7'access;

   type UserCallback is access procedure (timerno : Integer);

   -- Some combination of Prescaler and the Counter can result in
   -- different cadences
   type cadence_type is (One_Hz, One_KHz, One_Fourth_Hz);

   procedure SetupBasic
     (tmr     : access stm32.timers.Timer;
      cb      : UserCallback;
      cadence : cadence_type := One_Hz);

   -- codemd: end

   -- codemd: begin segment pwmtimer caption="PWM enabled pins"

   -- PC6 TIM3 CH1 AF2/AF3 or TIM8
   -- PC7 TIM3 CH2 AF2/AF3 or TIM8
   -- PC8 TIM3 CH3 AF2/AF3 or TIM8
   -- PC9 TIM3 CH4 AF2/AF3 or TIM8

   pwm_1     : constant access stm32.timers.Timer :=
     stm32.Device.Timer_3'access;
   pwm_pin_1 : STM32.GPIO.GPIO_Point renames stm32.Device.PC6;

   pwm_2     : constant access stm32.timers.Timer :=
     stm32.Device.Timer_3'access;
   pwm_pin_2 : STM32.GPIO.GPIO_Point renames stm32.Device.PC7;

   pwm_3     : constant access stm32.timers.Timer :=
     stm32.Device.Timer_8'access;
   pwm_pin_3 : STM32.GPIO.GPIO_Point renames stm32.Device.PC7;

   pwm4      : constant access stm32.timers.Timer :=
     stm32.Device.Timer_8'access;
   pwm_pin_4 : STM32.GPIO.GPIO_Point renames stm32.Device.PC8;

   -- codemd: end

   procedure SetupPWM
     (modulator : in out stm32.PWM.PWM_Modulator;
      tmr       : not null access stm32.timers.Timer;
      Channel   : stm32.timers.Timer_Channel;
      Point     : stm32.GPIO.GPIO_Point;
      alternate : stm32.GPIO_Alternate_Function;
      cadence   : stm32.pwm.Hertz := 30_000);

end toolkit.timers;
