```{.ada .bg-beige #lst-patterns lst-cap="Monitoring the USART for availability"}

File : serial_io-blocking.adb

0066 |    procedure Await_Send_Ready (This : access USART) is
0067 |    begin
0068 |       loop
0069 |          exit when This.Tx_Ready;
0070 |       end loop;
0071 |    end Await_Send_Ready;
0072 | 
0073 |    procedure Await_Data_Available (This : access USART) is
0074 |    begin
0075 |       loop
0076 |          exit when This.Rx_Ready;
0077 |       end loop;
0078 |    end Await_Data_Available;
```
