with stm32.Device;
with Ada.Interrupts.Names;

package body toolkit.timers is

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

end toolkit.timers;
