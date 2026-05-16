with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces;        use Interfaces;
with GNAT.Source_Info;  use GNAT.Source_Info;

with stm32.ADC;
with stm32.device;

with toolkit.rtclsi;
with toolkit.logs;
with toolkit.led;
pragma Elaborate (toolkit.led);
with toolkit.services;
pragma Elaborate (toolkit.services);

with toolkit.ADC;

procedure pot is
   myname : toolkit.logs.Source_Name_Type := "......";
   potv   : Unsigned_16;
   potvF  : toolkit.adc.Voltage_Type;
   potp  : stm32.ADC.ADC_Point;
begin

   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   potp :=
     toolkit.adc.Connect
       (stm32.Device.ADC_1'access, toolkit.adc.Pb1_Channel, stm32.Device.PB1);
   loop
      potv := toolkit.adc.Read (stm32.Device.ADC_1'access);
      potvf := toolkit.adc.Raw_To_Volts (potv);
      toolkit.logs.logger.Put_Line
        ( potv'Image & " ; " & potvF'Image , source => myname , fieldsep => ';' );

      delay 1.0;
   end loop;
end pot;
