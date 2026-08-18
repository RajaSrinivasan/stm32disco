```{.ada .bg-beige #lst-patterns lst-cap="Character Transmission"}
File : serial_io-binary.adb

0027 |       procedure Handle_Transmission is
0028 |          Next_Out : Storage_Element ;
0029 |          Empty : Boolean ;
0030 |       begin
0031 |          Outgoing_Msg.Get( Next_Out , Empty ) ;
0032 |          If Empty
0033 |          then
0034 |             Device.Disable_Interrupts (Source => Transmission_Complete);
0035 |             Outgoing_Msg.Signal_Transmission_Complete;
0036 |             Outgoing_Msg := null ;
0037 |          else
0038 |             Device.Transmit (UInt9(Next_Out)) ;
0039 |          end if ;
0040 |       end Handle_Transmission;
```
