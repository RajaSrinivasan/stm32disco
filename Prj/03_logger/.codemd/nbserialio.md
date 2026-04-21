```{.ada .bg-beige #lst-patterns lst-cap="Non-Blocking Serial I/O interface"}
File : serial_io-nonblocking.ads

0050 | package Serial_IO.Nonblocking is
0051 |    pragma Elaborate_Body;
0052 | 
0053 |    type Serial_Port
0054 |      (Device       : not null access USART;
0055 |       IRQ          : Interrupt_ID;
0056 |       IRQ_Priority : Interrupt_Priority)
0057 |    is limited private;
0058 | 
0059 |    procedure Send
0060 |      (This : in out Serial_Port;
0061 |       Msg  : not null access Message);
0062 |    --  Start sending the content of Msg.all, returning potentially
0063 |    --  prior to the completion of the message transmission
0064 | 
0065 |    procedure Receive
0066 |      (This : in out Serial_Port;
0067 |       Msg  : not null access Message)
0068 |    with
0069 |       Post => Msg.Length <= Msg.Physical_Size and
0070 |               (if Msg.Length > 0 then Msg.Content_At (Msg.Length) /= Msg.Terminator);
0071 |    --  Start receiving Msg.all content, ending when the specified
0072 |    --  Msg.Terminator character is received or the physical capacity
0073 |    --  of Msg.all is reached. The terminator character is not stored.
```
