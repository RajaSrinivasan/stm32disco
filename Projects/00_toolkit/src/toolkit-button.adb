package body toolkit.button is   

   procedure Connect_Ext_Button is
   begin
      Enable_Clock (Ext_Button_Point);
      Configure_IO (Ext_Button_Point, (Mode_In, Resistors => Pull_Up));
   end Connect_Ext_Button;

begin
   stm32.Board.Configure_User_Button_GPIO ;
end toolkit.button ;