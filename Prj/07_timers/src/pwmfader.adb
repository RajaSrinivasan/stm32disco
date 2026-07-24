with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with GNAT.Source_Info;  use GNAT.Source_Info;
with stm32.device;
with stm32.timers;
with stm32.PWM;
with toolkit.logs;
pragma Elaborate (toolkit.logs);

with toolkit.timers;
pragma Elaborate (toolkit.timers);

with cb;

procedure pwmfader is
   myname    : toolkit.logs.Source_Name_Type := "......";
   modulator : stm32.PWM.PWM_Modulator;
   dc        : Integer := cb.dutycycle;
begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.timers.SetupBasic
     (toolkit.timers.basic_1,
      cb.SetDutyCycle_Callback'Access,
      toolkit.timers.One_KHz);
   toolkit.timers.SetupBasic
     (toolkit.timers.basic_2, cb.LED_Toggle_Callback'Access);
   -- codemd: begin segment=pwmfader caption="Setup the PWM enabled timer"
   toolkit.timers.SetupPWM
     (modulator,
      toolkit.timers.pwm_1,
      stm32.timers.Channel_1,
      toolkit.timers.pwm_pin_1,
      stm32.Device.GPIO_AF_TIM3_2);
   loop

      if dc /= cb.dutycycle then
         dc := cb.dutycycle;
         modulator.Set_Duty_Cycle (dc);
         toolkit.logs.logger.Put_Line
           ("Main " & cb.dutycycle'Image, source => myname);
      end if;
      delay 0.1;
   end loop;
   -- codemd: end
end pwmfader;
