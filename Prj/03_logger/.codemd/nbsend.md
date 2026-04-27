```{.ada .bg-beige #lst-patterns lst-cap="Non blocking transmission"}
File : serial_io-nonblocking.adb

0136 |       procedure Start_Sending (Msg : not null access Message) is
0137 |       begin
0138 |          Outgoing_Msg := Msg;
0139 |          Next_Out := 1;
0140 | 
0141 |          Device.Enable_Interrupts (Parity_Error);
0142 |          Device.Enable_Interrupts (Error);
0143 |          Device.Enable_Interrupts (Transmission_Complete);
0144 |       end Start_Sending;
```
