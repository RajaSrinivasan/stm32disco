```{.ada .bg-beige #lst-patterns lst-cap="ADL support adapted for binary transmission"}
File : serial_io-binary.ads

0026 |    protected type Serial_Port
0027 |      (Device       : not null access USART;
0028 |       IRQ          : Interrupt_ID;
0029 |       IRQ_Priority : Interrupt_Priority)
0030 |      with Interrupt_Priority => IRQ_Priority
0031 |    is
0032 |       --procedure Initialize ;
0033 |       procedure Start_Sending (Msg : not null access Buffer );
0034 |       procedure Start_Receiving (Msg : not null access Buffer );
0035 | 
0036 |    private
0037 |       Outgoing_Msg : access Buffer ;
0038 |       Incoming_Msg : access Buffer ;
0039 |       procedure Handle_Transmission
0040 |       with Inline;
0041 |       procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
0042 |       with Inline;
0043 | 
0044 |       procedure ISR
0045 |       with Attach_Handler => IRQ;
0046 | 
0047 |    end Serial_Port;
```
