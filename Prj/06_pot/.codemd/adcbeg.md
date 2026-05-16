```{.ada .bg-beige #lst-patterns lst-cap="Setup the ADC component"}
File : toolkit-adc.adb

0171 |    STM32.Device.Reset_All_ADC_Units;
0172 |    STM32.Device.Enable_Clock (stm32.Device.ADC_1);
0173 |    STM32.ADC.Enable (stm32.Device.ADC_1);
0174 |    STM32.ADC.Configure_Unit
0175 |      (STM32.Device.ADC_1,
0176 |       stm32.ADC.ADC_Resolution_12_Bits,
0177 |       stm32.ADC.Right_Aligned);
```
