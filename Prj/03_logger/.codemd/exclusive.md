```{.ada .bg-beige #lst-patterns lst-cap="Exclusive access to each serial port"}
File : serial_io-nonblocking.ads

0079 |    protected type Serial_Port
0080 |      (Device       : not null access USART;
0081 |       IRQ          : Interrupt_ID;
0082 |       IRQ_Priority : Interrupt_Priority)
0083 |    with
0084 |       Interrupt_Priority => IRQ_Priority
0085 |    is
0086 | 
0087 |       procedure Start_Sending (Msg : not null access Message);
0088 | 
0089 |       procedure Start_Receiving (Msg : not null access Message);
0090 | 
0091 |    private
0092 | 
0093 |       Next_Out     : Positive;
0094 |       Outgoing_Msg : access Message;
0095 |       Incoming_Msg : access Message;
0096 | 
0097 |       procedure Handle_Transmission with Inline;
0098 |       procedure Handle_Reception    with Inline;
0099 |       procedure Detect_Errors (Is_Xmit_IRQ : Boolean) with Inline;
0100 | 
0101 |       procedure ISR with Attach_Handler => IRQ;
0102 | 
0103 |    end Serial_Port;
```
