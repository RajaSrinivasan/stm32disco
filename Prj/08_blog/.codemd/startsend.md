```{.ada .bg-beige #lst-patterns lst-cap="Initiating packet transmission"}
File : serial_io-binary.adb

0083 |       procedure Start_Sending (Msg : not null access Buffer) is
0084 |       begin
0085 | 
0086 |          Outgoing_Msg := Msg ;
0087 |          Device.Enable_Interrupts (Parity_Error);
0088 |          Device.Enable_Interrupts (Error);
0089 |          Device.Enable_Interrupts (Transmission_Complete);
0090 |          Handle_Transmission ;
0091 |       end Start_Sending;
```
