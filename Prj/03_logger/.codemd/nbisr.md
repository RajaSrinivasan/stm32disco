```{.ada .bg-beige #lst-patterns lst-cap="Non Blocking Interrupt Handling"}
File : serial_io-nonblocking.adb

0109 |       procedure ISR is
0110 |       begin
0111 |          --  check for data arrival
0112 |          if Device.Status (Read_Data_Register_Not_Empty) and then
0113 |            Device.Interrupt_Enabled (Received_Data_Not_Empty)
0114 |          then
0115 |             Detect_Errors (Is_Xmit_IRQ => False);
0116 |             Handle_Reception;
0117 |             Device.Clear_Status (Read_Data_Register_Not_Empty);
0118 |          end if;
0119 | 
0120 |          --  check for transmission ready
0121 |          if Device.Status (Transmission_Complete_Indicated) and then
0122 |            Device.Interrupt_Enabled (Transmission_Complete)
0123 |          then
0124 |             Detect_Errors (Is_Xmit_IRQ => True);
0125 |             Handle_Transmission;
0126 |             Device.Clear_Status (Transmission_Complete_Indicated);
0127 |          end if;
0128 |       end ISR;
```
