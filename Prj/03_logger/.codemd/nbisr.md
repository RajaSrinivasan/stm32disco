```{.ada .bg-beige #lst-patterns lst-cap="Non Blocking Interrupt Handling"}
File : serial_io-nonblocking.adb

0110 |       procedure ISR is
0111 |       begin
0112 |          --  check for data arrival
0113 |          if Device.Status (Read_Data_Register_Not_Empty) and then
0114 |            Device.Interrupt_Enabled (Received_Data_Not_Empty)
0115 |          then
0116 |             Detect_Errors (Is_Xmit_IRQ => False);
0117 |             Handle_Reception;
0118 |             Device.Clear_Status (Read_Data_Register_Not_Empty);
0119 |          end if;
0120 | 
0121 |          --  check for transmission ready
0122 |          if Device.Status (Transmission_Complete_Indicated) and then
0123 |            Device.Interrupt_Enabled (Transmission_Complete)
0124 |          then
0125 |             Detect_Errors (Is_Xmit_IRQ => True);
0126 |             Handle_Transmission;
0127 |             Device.Clear_Status (Transmission_Complete_Indicated);
0128 |          end if;
0129 |       end ISR;
```
