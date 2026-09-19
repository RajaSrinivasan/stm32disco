with stm32.Device;
with Ada.Interrupts.Names;

package body toolkit.timers is
   pragma SPARK_Mode (Off);

   ucb_isr6 : UserCallback;
   ucb_isr7 : UserCallback;

   protected Handler is
      procedure ISR6
      with Attach_Handler => Ada.Interrupts.Names.TIM6_DAC_Interrupt;
      procedure ISR7
      with Attach_Handler => Ada.Interrupts.Names.TIM7_Interrupt;
   end Handler;

   protected body Handler is
      procedure ISR6 is
      begin
         STM32.Timers.Clear_Pending_Interrupt
           (STM32.Device.Timer_6, STM32.Timers.Timer_Update_Interrupt);
         ucb_isr6.all (6);
      end ISR6;
      -- codemd: begin segment=basictmrisr caption="Interrupt Service Routine"
      procedure ISR7 is
      begin
         -- Required to clear the interrupt state with minimal delay.
         -- The user callback can focus on its own functions
         STM32.Timers.Clear_Pending_Interrupt
           (STM32.Device.Timer_7, STM32.Timers.Timer_Update_Interrupt);
         -- invoke user callback. The callback should also be extremely fast
         ucb_isr7.all (7);
      end ISR7;
      -- codemd: end
   end Handler;

   procedure SetupBasic
     (tmr     : access stm32.timers.Timer;
      cb      : UserCallback;
      cadence : cadence_type := One_Hz) is
   begin
      if tmr = basic_1 then
         ucb_isr6 := cb;
      elsif tmr = basic_2 then
         ucb_isr7 := cb;
      end if;

      -- codemd: begin segment=basicinit caption="Initialization - basic timers"
      STM32.Device.Enable_Clock (tmr.all);
      case cadence is
         when One_Hz =>
            stm32.Timers.Configure
              (tmr.all, Prescaler => 8399, Period => 9999);

         when One_KHz =>
            stm32.Timers.Configure
              (tmr.all, Prescaler => 16799, Period => 499);

         when One_Fourth_Hz =>
            stm32.Timers.Configure
              (tmr.all, Prescaler => 41999, Period => 7999);
      end case;
      stm32.timers.Set_Autoreload_Preload (tmr.all, true);
      stm32.timers.Enable_Interrupt
        (tmr.all, stm32.timers.Timer_Update_Interrupt);
      stm32.timers.Enable (tmr.all);
      -- codemd: end

   end SetupBasic;

   procedure SetupPWM
     (modulator : in out STM32.PWM.PWM_Modulator;
      tmr       : not null access STM32.Timers.Timer;
      Channel   : STM32.Timers.Timer_Channel;
      Point     : STM32.GPIO.GPIO_Point;
      Alternate : STM32.GPIO_Alternate_Function;
      Cadence   : STM32.PWM.Hertz := 30_000) is
   begin
      --  1. Gate peripheral clocks
      STM32.Device.Enable_Clock (tmr.all);
      STM32.Device.Enable_Clock (Point.Periph.all);

      --  2. Configure timer frequency for requested cadence
      STM32.PWM.Configure_PWM_Timer (tmr, Cadence);

      --  3. Attach channel to GPIO pin with alternate function
      STM32.PWM.Attach_PWM_Channel
        (modulator,
         tmr,
         Channel,
         Point,
         Alternate,
         Polarity => STM32.Timers.High,
         AF_Speed => STM32.GPIO.Speed_High);

      --  4. Start the counter
      STM32.Timers.Enable (tmr.all);

      --  5. Enable PWM output and set default duty cycle
      modulator.Enable_Output;
      modulator.Set_Duty_Cycle (50);
   end SetupPWM;
end toolkit.timers;
