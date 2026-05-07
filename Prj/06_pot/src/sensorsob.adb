
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces ; use Interfaces ;
with GNAT.Source_Info ; use GNAT.Source_Info;

-- STM32F4 Discovery board has a set of ADC's. The VRef, the MCU temperature and Vbat can be
-- read using the ADCs. This projectlet demonstrates the configuration and reading of these values.
-- VRef is of course used in most applications - where the ADC results are directly impacted by the VRef.
-- VBat is not particularly useful in our situation and should match VRef
-- MCU Temperature may be an interesting measurement. We can artificially heat up the board and see the
--  response. For example how long it takes before the board temperature reaches normal.

with toolkit.rtclsi ;
with toolkit.logs ;
with toolkit.led ; pragma Elaborate( toolkit.led ) ;
with toolkit.services; pragma Elaborate( toolkit.services ) ;

with toolkit.ADC ;
procedure sensorsob is
   myname : toolkit.logs.Source_Name_Type := "......" ;
   VBat, Temp : Unsigned_16 ;

   VBatF : toolkit.adc.Voltage_Type ;
   -- Result: around 4.57V
   -- On the STM32F4 Discovery, VBat is connected to the 5V USB rail via a diode 
   --  (not a real battery), so the diode drop accounts for the difference:

   TempF : toolkit.adc.Temperature_Type ;
   -- Results: around 61°C
   -- That's plausible for the die temperature of an MCU that has been running 
   --  — ambient might be 25°C but the die runs hotter, 
   --  especially near voltage regulators on the Discovery board.


begin

   Move (Source => Enclosing_Entity 
         , Target => myname
         , drop => Ada.Strings.Right 
         , pad => ' ' ) ;
   toolkit.adc.Initialize_Onboard_Channels ;

   loop

      toolkit.adc.Read( VBat, Temp );
      VBatf := toolkit.adc.Raw_To_Volts_Vbat( VBat );
      TempF := toolkit.adc.Raw_To_Celsius( Temp );

      toolkit.logs.logger.Put_Line( " VBat= " & VBat'Image 
                                  & " VBatF= " & VBatF'Image
                                  & " Temp= " & Temp'Image 
                                  & " TempF= " & TempF'Image 
                                  , source => myname ) ; 

      delay 10.0 ;
   end loop ;
end sensorsob ;