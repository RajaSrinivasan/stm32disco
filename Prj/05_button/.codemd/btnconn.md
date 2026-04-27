```{.ada .bg-beige #lst-patterns lst-cap="Connect and initialize external pushbutton"}
File : toolkit-button.adb

0004 |    procedure Connect_Ext_Button (point : GPIO_Point 
0005 |                                        := Ext_Button_Point ) is
0006 |    begin
0007 |       Enable_Clock (point);
0008 |       Configure_IO (point, (Mode_In, Resistors => Pull_Up));
0009 |    end Connect_Ext_Button;
```
