```{.ada .bg-beige #lst-patterns lst-cap="Low level transmit and receive operations"}

File : serial_io-blocking.adb

0037 |    procedure Send (This : in out Serial_Port;  Msg : not null access Message) is
0038 |    begin
0039 |       for Next in 1 .. Msg.Length loop
0040 |          Await_Send_Ready (This.Device);
0041 |          This.Device.Transmit
0042 |            (Character'Pos (Msg.Content_At (Next)));
0043 |       end loop;
0044 |    end Send;
0045 | 
0046 |    procedure Receive (This : in out Serial_Port;  Msg : not null access Message) is
0047 |       Received_Char : Character;
0048 |       Raw           : HAL.UInt9;
0049 |    begin
0050 |       Msg.Clear;
0051 |       Receiving : for K in 1 .. Msg.Physical_Size loop
0052 |          Await_Data_Available (This.Device);
0053 |          This.Device.Receive (Raw);
0054 |          Received_Char := Character'Val (Raw);
0055 |          Await_Send_Ready (This.Device);
0056 |          This.Device.Transmit
0057 |            (Character'Pos (Received_Char));
0058 |          exit Receiving when Received_Char = Msg.Terminator;
0059 |          Msg.Append (Received_Char);
0060 |       end loop Receiving;
0061 |    end Receive;
```
