
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces ; use Interfaces ;
with GNAT.Source_Info ; use GNAT.Source_Info;

with stm32.ADC ;
with stm32.device ;

with toolkit.rtclsi ;
with toolkit.logs ;
with toolkit.led ; pragma Elaborate( toolkit.led ) ;
with toolkit.services; pragma Elaborate( toolkit.services ) ;

with toolkit.ADC ;

procedure batt is
   myname : toolkit.logs.Source_Name_Type := "......" ;
   batv : Unsigned_16 ;
   BatVF : toolkit.adc.Voltage_Type ;
   battp : stm32.ADC.ADC_Point ;
begin

   Move (Source => Enclosing_Entity 
         , Target => myname
         , drop => Ada.Strings.Right 
         , pad => ' ' ) ;

   -- toolkit.adc.Initialize_Onboard_Channels ;
   battp := toolkit.adc.Connect( stm32.Device.ADC_1'access 
                               , toolkit.adc.Pb0_Channel 
                               , stm32.Device.PB0 );
   loop
      batv := toolkit.adc.Read( stm32.Device.ADC_1'access );
      batvf := toolkit.adc.Raw_To_Volts( batv );
      toolkit.logs.logger.Put_Line( " batv= " & batv'Image 
                                  & " batvF= " & batvF'Image
                                  , source => myname ) ; 

      delay 1.0 ;
   end loop ;
end batt ;