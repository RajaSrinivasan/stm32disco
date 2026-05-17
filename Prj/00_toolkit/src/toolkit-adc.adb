with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with GNAT.Source_Info; use GNAT.Source_Info;
with STM32.Device;

with stm32_svd.adc;

with toolkit.logs ;

package body toolkit.adc is

   --codemd: begin segment=adcchan caption="Setup the ADC channels"
   procedure Initialize_Onboard_Channels is
      use stm32.ADC ;
      conversions : Regular_Channel_Conversions :=
        ((VBat_Channel, Sample_480_Cycles),
         (stm32.Device.Temperature_Channel, Sample_480_Cycles));

   begin

      Configure_Regular_Conversions
        (STM32.Device.ADC_1,
         False,
         Software_Triggered,
         False,
         conversions);

   end Initialize_Onboard_Channels;
   --codemd: end 

   procedure Read_VBat (VBat : out Unsigned_16) is
   begin
      STM32_SVD.ADC.C_ADC_Periph.CCR.TSVREFE := False;
      STM32_SVD.ADC.C_ADC_Periph.CCR.VBATE := True;

      -- small stabilization delay recommended (~10 Âµs)
      STM32.ADC.Clear_Status
        (STM32.Device.ADC_1, STM32.ADC.Regular_Channel_Conversion_Complete);
      STM32.ADC.Start_Conversion (STM32.Device.ADC_1);
      while not STM32.ADC.Status
                  (STM32.Device.ADC_1,
                   STM32.ADC.Regular_Channel_Conversion_Complete)
      loop
         null;
      end loop;
      VBat := Unsigned_16 (STM32.ADC.Conversion_Value (STM32.Device.ADC_1));
   end Read_VBat;
   --codemd: begin segment=readtemp caption="Read the temperature"
   procedure Read_Temp (Temp : out Unsigned_16) is
      use stm32.ADC ;
   begin
      STM32_SVD.ADC.C_ADC_Periph.CCR.VBATE := False;
      STM32_SVD.ADC.C_ADC_Periph.CCR.TSVREFE := True;

      Clear_Status
        (STM32.Device.ADC_1, Regular_Channel_Conversion_Complete);
      Start_Conversion (STM32.Device.ADC_1);
      while not Status
                  (STM32.Device.ADC_1,
                   Regular_Channel_Conversion_Complete)
      loop
         null;
      end loop;
      Temp := Unsigned_16 (Conversion_Value (STM32.Device.ADC_1));
   end Read_Temp;

   procedure Read (VBat : out Unsigned_16; Temp : out Unsigned_16) is
   begin
      Read_VBat (VBat);
      Read_Temp (Temp);
   end Read;
   -- codemd: end

   --codemd: begin segment=vbatval caption="Raw counts conversion - Voltages"
   function Raw_To_Volts (Raw : Unsigned_16) return Voltage_Type is
      V_Ref : constant Float := 3.3;
   begin
      return Voltage_Type ((Float (Raw) / 4095.0) * V_Ref);
   end Raw_To_Volts;

   function Raw_To_Volts_Vbat (Raw : Unsigned_16) 
                              return Voltage_Type is
      V_Ref        : constant Float := 3.3;
      VBat_Divisor : constant Float := 4.0; -- internal divider
   begin
      return Voltage_Type ((Float (Raw) / 4095.0) 
                           * V_Ref 
                           * VBat_Divisor);
   end Raw_To_Volts_VBat;
   --codemd: end


   function Raw_To_Celsius_Calibrated (Raw : Unsigned_16) return Float is
      TS_CAL1 : Unsigned_16
      with Import, Address => System'To_Address (16#1FFF7A2C#);
      TS_CAL2 : Unsigned_16
      with Import, Address => System'To_Address (16#1FFF7A2E#);
   begin
      return
        80.0 * (Float (Raw) - Float (TS_CAL1))
        / (Float (TS_CAL2) - Float (TS_CAL1))
        + 30.0;
      --  80.0 = span between cal points (110 - 30)
      --  30.0 = lower cal temperature
   end Raw_To_Celsius_Calibrated;

   --codemd: begin segment=tempval caption="Raw counts Temperature - deg C"
   function Raw_To_Celsius (Raw : Unsigned_16) 
                           return Temperature_Type is
      V_Ref     : constant Float := 3.3;
      V_25      : constant Float := 0.760;   -- volts at 25 °C
      Avg_Slope : constant Float := 0.0025;  -- 2.5 mV/°C
      V_Sense   : Float;
   begin
      V_Sense := (Float (Raw) / 4095.0) * V_Ref;
      return Temperature_Type (((V_Sense - V_25) / Avg_Slope) 
                              + 25.0);
   end Raw_To_Celsius;
   --codemd: end 

   function Connect
     (adc     : access stm32.ADC.Analog_To_Digital_Converter;
      channel : stm32.ADC.Analog_Input_Channel;
      pin     : STM32.GPIO.GPIO_Point) return stm32.ADC.ADC_Point
   is
      result      : stm32.ADC.ADC_Point;
      Config      : STM32.GPIO.GPIO_Port_Configuration;
      conversions : stm32.ADC.Regular_Channel_Conversions :=
        (1 => (channel, stm32.ADC.Sample_480_Cycles));

   begin

      STM32.Device.Enable_Clock (pin);
      Config :=
        (Mode      => STM32.GPIO.Mode_Analog,
         Resistors => STM32.GPIO.Floating,
         others    => <>);
      STM32.GPIO.Configure_IO (Pin, Config);
      STM32.ADC.Configure_Regular_Conversions
        (adc.all,
         Continuous  => False,
         Trigger     => STM32.ADC.Software_Triggered,
         Enable_EOC  => True,
         Conversions => conversions);

      result.adc := adc;
      result.Channel := channel;

      return result;
   end Connect;

   function Read
     (adc : access stm32.ADC.Analog_To_Digital_Converter) return Unsigned_16 is
   begin
      STM32.ADC.Clear_Status
        (adc.all, STM32.ADC.Regular_Channel_Conversion_Complete);

      --  Trigger conversion
      STM32.ADC.Start_Conversion (adc.all);

      --  Wait for completion
      while not STM32.ADC.Status
                  (adc.all, STM32.ADC.Regular_Channel_Conversion_Complete)
      loop
         null;
      end loop;
      return Unsigned_16 (STM32.ADC.Conversion_Value (adc.all));
   end Read;

begin
   --codemd: begin segment=adcbeg caption="Setup the ADC component"
   STM32.Device.Reset_All_ADC_Units;
   STM32.Device.Enable_Clock (stm32.Device.ADC_1);
   STM32.ADC.Enable (stm32.Device.ADC_1);
   STM32.ADC.Configure_Unit
     (STM32.Device.ADC_1,
      stm32.ADC.ADC_Resolution_12_Bits,
      stm32.ADC.Right_Aligned);
   --codemd: end
end toolkit.adc;
