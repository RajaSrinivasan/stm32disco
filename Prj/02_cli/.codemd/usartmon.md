```{.ada .bg-beige #lst-patterns lst-cap="Monitoring the USART for availability"}
File : serial_io-blocking.adb

0068 |    procedure Await_Send_Ready (This : access USART) is
0069 |    begin
0070 |       loop
0071 |          exit when This.Tx_Ready;
0072 |       end loop;
0073 |    end Await_Send_Ready;
0074 | 
0075 |    procedure Await_Data_Available (This : access USART) is
0076 |    begin
0077 |       loop
0078 |          exit when This.Rx_Ready;
0079 |       end loop;
0080 |    end Await_Data_Available;
```
