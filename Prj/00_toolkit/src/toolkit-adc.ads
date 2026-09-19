with Interfaces; use Interfaces;
with STM32.Device;
with STM32.ADC;
with STM32.GPIO;

package toolkit.adc is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;
   procedure Initialize_Onboard_Channels;
   procedure Read (VBat : out Unsigned_16; Temp : out Unsigned_16);
   type Voltage_Type is delta 0.1 digits 2;
   -- Assuming 12 bit conversion
   function Raw_To_Volts_Vbat (Raw : Unsigned_16) return Voltage_Type;
   function Raw_To_Volts (Raw : Unsigned_16) return Voltage_Type;

   -- codemd: begin segment=tempfixed caption="Match the measurement accuracy"
   type Temperature_Type is delta 0.1 digits 3;
   function Raw_To_Celsius (Raw : Unsigned_16) return Temperature_Type;
   -- codemd: end

   function Connect
     (adc     : access stm32.ADC.Analog_To_Digital_Converter;
      channel : stm32.ADC.Analog_Input_Channel;
      pin     : STM32.GPIO.GPIO_Point) return stm32.ADC.ADC_Point;
   function Read
     (adc : access stm32.ADC.Analog_To_Digital_Converter) return Unsigned_16;
   Pb0_Channel : stm32.adc.Analog_Input_Channel := 8;
   Pb1_Channel : stm32.adc.Analog_Input_Channel := 9;


end toolkit.adc;
