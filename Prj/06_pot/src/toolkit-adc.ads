with Interfaces ; use Interfaces;
with STM32.Device ;
with STM32.ADC ;

package toolkit.adc is
   pragma Elaborate_Body ;
   procedure Initialize_Onboard_Channels ;
   procedure Read( VBat : out Unsigned_16 ;
                   Temp : out Unsigned_16 );
   type Voltage_Type is delta 0.1 digits 2 ;
   function Raw_To_Volts (Raw : Unsigned_16) return Voltage_Type ;
   type Temperature_Type is delta 0.1 digits 3 ;
   function Raw_To_Celsius (Raw : Unsigned_16) return Temperature_Type ;
end toolkit.adc;
