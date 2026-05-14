```{.ada .bg-beige #lst-patterns lst-cap="Setup the ADC channels"}
File : toolkit-adc.adb

0012 |    procedure Initialize_Onboard_Channels is
0013 |       use stm32.ADC ;
0014 |       conversions : Regular_Channel_Conversions :=
0015 |         ((VBat_Channel, Sample_480_Cycles),
0016 |          (stm32.Device.Temperature_Channel, Sample_480_Cycles));
0017 | 
0018 |    begin
0019 | 
0020 |       Configure_Regular_Conversions
0021 |         (STM32.Device.ADC_1,
0022 |          False,
0023 |          Software_Triggered,
0024 |          False,
0025 |          conversions);
0026 | 
0027 |    end Initialize_Onboard_Channels;
```
