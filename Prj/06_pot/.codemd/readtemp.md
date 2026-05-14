```{.ada .bg-beige #lst-patterns lst-cap="Read the temperature"}
File : toolkit-adc.adb

0048 |    procedure Read_Temp (Temp : out Unsigned_16) is
0049 |       use stm32.ADC ;
0050 |    begin
0051 |       STM32_SVD.ADC.C_ADC_Periph.CCR.VBATE := False;
0052 |       STM32_SVD.ADC.C_ADC_Periph.CCR.TSVREFE := True;
0053 | 
0054 |       Clear_Status
0055 |         (STM32.Device.ADC_1, Regular_Channel_Conversion_Complete);
0056 |       Start_Conversion (STM32.Device.ADC_1);
0057 |       while not Status
0058 |                   (STM32.Device.ADC_1,
0059 |                    Regular_Channel_Conversion_Complete)
0060 |       loop
0061 |          null;
0062 |       end loop;
0063 |       Temp := Unsigned_16 (Conversion_Value (STM32.Device.ADC_1));
0064 |    end Read_Temp;
0065 | 
0066 |    procedure Read (VBat : out Unsigned_16; Temp : out Unsigned_16) is
0067 |    begin
0068 |       Read_VBat (VBat);
0069 |       Read_Temp (Temp);
0070 |    end Read;
```
