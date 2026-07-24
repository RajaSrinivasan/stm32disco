```{.ada .bg-beige #lst-patterns lst-cap="Setup the PWM enabled timer"}
File : pwmfader.adb

0031 |    toolkit.timers.SetupPWM
0032 |      (modulator,
0033 |       toolkit.timers.pwm_1,
0034 |       stm32.timers.Channel_1,
0035 |       toolkit.timers.pwm_pin_1,
0036 |       stm32.Device.GPIO_AF_TIM3_2);
0037 |    loop
0038 | 
0039 |       if dc /= cb.dutycycle then
0040 |          dc := cb.dutycycle;
0041 |          modulator.Set_Duty_Cycle (dc);
0042 |          toolkit.logs.logger.Put_Line
0043 |            ("Main " & cb.dutycycle'Image, source => myname);
0044 |       end if;
0045 |       delay 0.1;
0046 |    end loop;
```
