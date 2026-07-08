with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces;        use Interfaces;
with GNAT.Source_Info;  use GNAT.Source_Info;
with Ada.Synchronous_Task_Control;

-- STM32F4 Discovery board has a set of ADC's. The VRef, the MCU temperature and Vbat can be
-- read using the ADCs. This projectlet demonstrates the configuration and reading of these values.
-- VRef is of course used in most applications - where the ADC results are directly impacted by the VRef.
-- VBat is not particularly useful in our situation and should match VRef
-- MCU Temperature may be an interesting measurement. We can artificially heat up the board and see the
--  response. For example how long it takes before the board temperature reaches normal.

with toolkit.rtclsi;
with toolkit.logs;
with toolkit.led;
pragma Elaborate (toolkit.led);
--with toolkit.services;
--pragma Elaborate (toolkit.services);

with toolkit.ADC;

with toolkit.timers;
with cb;

procedure sensorsob is
   myname : toolkit.logs.Source_Name_Type := "......";

   VBat, Temp : Unsigned_16;

   VBatF : toolkit.adc.Voltage_Type;
   TempF : toolkit.adc.Temperature_Type;

begin

   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.adc.Initialize_Onboard_Channels;
   toolkit.timers.SetupBasic
     (toolkit.timers.basic_1,
      cb.SensorsOnboard_Callback'Access,
      toolkit.timers.One_Fourth_Hz);
   toolkit.timers.SetupBasic
     (toolkit.timers.basic_2, cb.LED_Toggle_Callback'Access);
   -- codemd: begin segment=adcwait caption="Wait for timer"
   loop
      Ada.Synchronous_Task_Control.Suspend_Until_True (cb.TimeToReadSensors);
      toolkit.adc.Read (VBat, Temp);
      VBatf := toolkit.adc.Raw_To_Volts_Vbat (VBat);
      TempF := toolkit.adc.Raw_To_Celsius (Temp);
      toolkit.logs.logger.Put_Line
        (" VBat= "
         & VBat'Image
         & " VBatF= "
         & VBatF'Image
         & " Temp= "
         & Temp'Image
         & " TempF= "
         & TempF'Image,
         source => myname);
   end loop;
   -- codemd: end
end sensorsob;
