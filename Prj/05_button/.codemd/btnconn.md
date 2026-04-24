```{.ada .bg-beige #lst-patterns lst-cap="Connect and initialize external pushbutton"}
File : toolkit-button.adb

0004 |    procedure Connect_Ext_Button (point : GPIO_Point := Ext_Button_Point ) is
0005 |    begin
0006 |       Enable_Clock (point);
0007 |       Configure_IO (point, (Mode_In, Resistors => Pull_Up));
0008 |    end Connect_Ext_Button;
```
