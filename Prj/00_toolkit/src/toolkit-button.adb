package body toolkit.button is   

   -- codemd: begin segment=btnconn caption="Connect and initialize external pushbutton"
   procedure Connect_Ext_Button (point : GPIO_Point 
                                       := Ext_Button_Point ) is
   begin
      Enable_Clock (point);
      Configure_IO (point, (Mode_In, Resistors => Pull_Up));
   end Connect_Ext_Button;
   -- codemd: end
   
begin
   stm32.Board.Configure_User_Button_GPIO ;
end toolkit.button ;