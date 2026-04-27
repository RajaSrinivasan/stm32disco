```{.ada .bg-beige #lst-patterns lst-cap="Low level transmit and receive operations"}
File : serial_io-blocking.adb

0037 |    procedure Send (This : in out Serial_Port;  
0038 |                    Msg : not null access Message) is
0039 |    begin
0040 |       for Next in 1 .. Msg.Length loop
0041 |          Await_Send_Ready (This.Device);
0042 |          This.Device.Transmit
0043 |            (Character'Pos (Msg.Content_At (Next)));
0044 |       end loop;
0045 |    end Send;
0046 | 
0047 |    procedure Receive (This : in out Serial_Port;  
0048 |                       Msg : not null access Message) is
0049 |       Received_Char : Character;
0050 |       Raw           : HAL.UInt9;
0051 |    begin
0052 |       Msg.Clear;
0053 |       Receiving : for K in 1 .. Msg.Physical_Size loop
0054 |          Await_Data_Available (This.Device);
0055 |          This.Device.Receive (Raw);
0056 |          Received_Char := Character'Val (Raw);
0057 |          Await_Send_Ready (This.Device);
0058 |          This.Device.Transmit
0059 |            (Character'Pos (Received_Char));
0060 |          exit Receiving when Received_Char = Msg.Terminator;
0061 |          Msg.Append (Received_Char);
0062 |       end loop Receiving;
0063 |    end Receive;
```
