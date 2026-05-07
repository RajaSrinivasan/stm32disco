with STM32.Device ;

with stm32_svd.adc ;

package body toolkit.adc is

   procedure Initialize_Onboard_Channels is
      conversions : stm32.ADC.Regular_Channel_Conversions 
                  := ( ( stm32.ADC.VBat_Channel , stm32.ADC.Sample_480_Cycles )
                     , ( stm32.Device.Temperature_Channel , stm32.ADC.Sample_480_Cycles ) ) ;

   begin      

      STM32.ADC.Configure_Regular_Conversions( STM32.Device.ADC_1 
                                         , False
                                         , STM32.ADC.Software_Triggered
                                         , False
                                         , conversions ) ;

   end Initialize_Onboard_Channels ;

   procedure Read_VBat (VBat : out Unsigned_16) is
   begin
      STM32_SVD.ADC.C_ADC_Periph.CCR.TSVREFE := False;
      STM32_SVD.ADC.C_ADC_Periph.CCR.VBATE   := True;

      -- small stabilization delay recommended (~10 µs)
      STM32.ADC.Clear_Status (STM32.Device.ADC_1,
                              STM32.ADC.Regular_Channel_Conversion_Complete);
      STM32.ADC.Start_Conversion (STM32.Device.ADC_1);
      while not STM32.ADC.Status (STM32.Device.ADC_1,
                                 STM32.ADC.Regular_Channel_Conversion_Complete) loop
         null;
      end loop;
      VBat := Unsigned_16 (STM32.ADC.Conversion_Value (STM32.Device.ADC_1));
   end Read_VBat;

   procedure Read_Temp (Temp : out Unsigned_16) is
   begin
      STM32_SVD.ADC.C_ADC_Periph.CCR.VBATE   := False;
      STM32_SVD.ADC.C_ADC_Periph.CCR.TSVREFE := True;

      STM32.ADC.Clear_Status (STM32.Device.ADC_1,
                              STM32.ADC.Regular_Channel_Conversion_Complete);
      STM32.ADC.Start_Conversion (STM32.Device.ADC_1);
      while not STM32.ADC.Status (STM32.Device.ADC_1,
                                 STM32.ADC.Regular_Channel_Conversion_Complete) loop
         null;
      end loop;
      Temp := Unsigned_16 (STM32.ADC.Conversion_Value (STM32.Device.ADC_1));
   end Read_Temp;

   procedure Read( VBat : out Unsigned_16 ;
                   Temp : out Unsigned_16 ) is
   begin
      Read_VBat (VBat ) ;
      Read_Temp( Temp ) ;
   end Read ;

   procedure Read_Obs( VBat : out Unsigned_16 ;
                   Temp : out Unsigned_16 ) is
      VRef : Unsigned_16 ;
   begin
      stm32.ADC.Clear_Status( stm32.Device.ADC_1 , stm32.ADC.Regular_Channel_Conversion_Complete );
      VBat := 0 ; Temp := 0 ;
      stm32.ADC.Start_Conversion( stm32.Device.ADC_1 );
      -- VBAT (rank 1)
      while not STM32.ADC.Status (stm32.Device.ADC_1, STM32.ADC.Regular_Channel_Conversion_Complete) loop
         null;
      end loop;
      VBat := Unsigned_16(stm32.ADC.Conversion_Value( stm32.Device.ADC_1 ) );
      -- Temp (rank 2)
      stm32.ADC.Start_Conversion( stm32.Device.ADC_1 );
      while not STM32.ADC.Status (stm32.Device.ADC_1, STM32.ADC.Regular_Channel_Conversion_Complete) loop
         null;
      end loop;
      VRef := Unsigned_16(stm32.ADC.Conversion_Value( stm32.Device.ADC_1 )) ;
      stm32.ADC.Start_Conversion( stm32.Device.ADC_1 );
      while not STM32.ADC.Status (stm32.Device.ADC_1, STM32.ADC.Regular_Channel_Conversion_Complete) loop
         null;
      end loop;
      Temp := Unsigned_16(stm32.ADC.Conversion_Value( stm32.Device.ADC_1 )) ;
      Temp := VRef ;
   end Read_Obs ;

   function Raw_To_Volts (Raw : Unsigned_16) return Voltage_Type is
      V_Ref        : constant Float := 3.3;
   begin
       return Voltage_Type((Float (Raw) / 4095.0) * V_Ref ) ;
   end Raw_To_Volts;

   function Raw_To_Volts_Vbat (Raw : Unsigned_16) return Voltage_Type is
      V_Ref        : constant Float := 3.3;
      VBat_Divisor : constant Float := 4.0;  -- internal ÷4 divider
   begin
       return Voltage_Type((Float (Raw) / 4095.0) * V_Ref * VBat_Divisor) ;
   end Raw_To_Volts_VBat ;

   function Raw_To_Celsius_Calibrated (Raw : Unsigned_16) return Float is
      TS_CAL1 : Unsigned_16
         with Import, Address => System'To_Address (16#1FFF7A2C#);
      TS_CAL2 : Unsigned_16
         with Import, Address => System'To_Address (16#1FFF7A2E#);
   begin
      return 80.0 * (Float (Raw)     - Float (TS_CAL1))
                  / (Float (TS_CAL2) - Float (TS_CAL1))
         + 30.0;
      --  80.0 = span between cal points (110 - 30)
      --  30.0 = lower cal temperature
   end Raw_To_Celsius_Calibrated;

   function Raw_To_Celsius (Raw : Unsigned_16) return Temperature_Type is
      V_Ref      : constant Float := 3.3;
      V_25       : constant Float := 0.760;   -- volts at 25°C
      Avg_Slope  : constant Float := 0.0025;  -- 2.5 mV/°C
      V_Sense    : Float;
   begin
      V_Sense := (Float (Raw) / 4095.0) * V_Ref;
      return Temperature_Type(((V_Sense - V_25) / Avg_Slope) + 25.0);
   end Raw_To_Celsius;

   function Connect( adc : access stm32.ADC.Analog_To_Digital_Converter ;
                     channel : stm32.ADC.Analog_Input_Channel ;
                     pin : STM32.GPIO.GPIO_Point ) 
                     return stm32.ADC.ADC_Point is
      result : stm32.ADC.ADC_Point ;
      Config : STM32.GPIO.GPIO_Port_Configuration ;
      conversions : stm32.ADC.Regular_Channel_Conversions 
                  := ( 1 => ( channel , stm32.ADC.Sample_480_Cycles ) ) ;

   begin

      STM32.Device.Enable_Clock (pin);
      Config := (Mode => STM32.GPIO.Mode_Analog,
                 Resistors   => STM32.GPIO.Floating,
                 others      => <>);
      STM32.GPIO.Configure_IO (Pin, Config);
      STM32.ADC.Configure_Regular_Conversions
         (adc.all ,
          Continuous  => False,
          Trigger     => STM32.ADC.Software_Triggered,
          Enable_EOC  => True,
          Conversions => conversions ) ;

      result.adc := adc ;
      result.Channel := channel ;

      return result ;
   end Connect ;

   function Read( adc : access stm32.ADC.Analog_To_Digital_Converter ) 
            return Unsigned_16 is
   begin
      STM32.ADC.Clear_Status
         (adc.all ,
          STM32.ADC.Regular_Channel_Conversion_Complete);

      --  Trigger conversion
      STM32.ADC.Start_Conversion (adc.all);

      --  Wait for completion
      while not STM32.ADC.Status(adc.all ,
                                 STM32.ADC.Regular_Channel_Conversion_Complete)
      loop
         null;
      end loop;
      return Unsigned_16 (STM32.ADC.Conversion_Value (adc.all));
   end Read ;

begin
   STM32.Device.Reset_All_ADC_Units ;
   STM32.Device.Enable_Clock (stm32.Device.ADC_1) ;
   STM32.ADC.Enable( stm32.Device.ADC_1 );
   STM32.ADC.Configure_Unit( STM32.Device.ADC_1 ,
                            stm32.ADC.ADC_Resolution_12_Bits ,
                            stm32.ADC.Right_Aligned );
end toolkit.adc ;