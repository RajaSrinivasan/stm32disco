```{.ada .bg-beige #lst-patterns lst-cap="Exclusive access to each serial port"}
File : serial_io-nonblocking.ads

0078 |    protected type Serial_Port
0079 |      (Device       : not null access USART;
0080 |       IRQ          : Interrupt_ID;
0081 |       IRQ_Priority : Interrupt_Priority)
0082 |    with
0083 |       Interrupt_Priority => IRQ_Priority
0084 |    is
0085 | 
0086 |       procedure Start_Sending (Msg : not null access Message);
0087 | 
0088 |       procedure Start_Receiving (Msg : not null access Message);
0089 | 
0090 |    private
0091 | 
0092 |       Next_Out     : Positive;
0093 |       Outgoing_Msg : access Message;
0094 |       Incoming_Msg : access Message;
0095 | 
0096 |       procedure Handle_Transmission with Inline;
0097 |       procedure Handle_Reception    with Inline;
0098 |       procedure Detect_Errors (Is_Xmit_IRQ : Boolean) with Inline;
0099 | 
0100 |       procedure ISR with Attach_Handler => IRQ;
0101 | 
0102 |    end Serial_Port;
```
