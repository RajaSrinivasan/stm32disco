```{.ada .bg-beige #lst-patterns lst-cap="Non blocking transmission"}
File : serial_io-nonblocking.adb

0135 |       procedure Start_Sending (Msg : not null access Message) is
0136 |       begin
0137 |          Outgoing_Msg := Msg;
0138 |          Next_Out := 1;
0139 | 
0140 |          Device.Enable_Interrupts (Parity_Error);
0141 |          Device.Enable_Interrupts (Error);
0142 |          Device.Enable_Interrupts (Transmission_Complete);
0143 |       end Start_Sending;
```
