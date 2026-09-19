with STM32.Board;  use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO;   use STM32.GPIO;

package toolkit.button is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;
   Ext_Button_Point : GPIO_Point renames PD0;
   procedure Connect_Ext_Button (point : GPIO_Point := Ext_Button_Point);
end toolkit.button;
