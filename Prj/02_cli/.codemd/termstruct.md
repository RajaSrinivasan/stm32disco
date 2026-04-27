```{.ada .bg-beige #lst-patterns lst-cap="Specification for the interface"}
File : serial_io.ads

0040 |    type Peripheral_Descriptor is record
0041 |       Transceiver    : not null access USART;
0042 |       Transceiver_AF : GPIO_Alternate_Function;
0043 |       Tx_Pin         : GPIO_Point;
0044 |       Rx_Pin         : GPIO_Point;
0045 |    end record;
0046 | 
0047 |    -- Configuration for the Serial port
0048 |    -- Typical:
0049 |    --   115200 baud, 8 data bits,  1 stop bit, no parity
0050 |    --   no flow control
0051 |     procedure Configure
0052 |      (Device    : access USART;
0053 |       Baud_Rate : Baud_Rates;
0054 |       Parity    : Parities     := No_Parity;
0055 |       Data_Bits : Word_Lengths := Word_Length_8;
0056 |       End_Bits  : Stop_Bits    := Stopbits_1;
0057 |       Control   : Flow_Control := No_Flow_Control);  
0058 | 
```
