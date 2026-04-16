```{.ada .bg-beige #lst-patterns lst-cap="GPIO pins for interaction"}

File : peripherals_blocking.ads

0041 |    --  the USART selection is arbitrary but the AF number and the pins must
0042 |    --  be those required by that USART
0043 |    Peripheral : constant Serial_IO.Peripheral_Descriptor :=
0044 |                   (Transceiver    => USART_1'Access,
0045 |                    Transceiver_AF => GPIO_AF_USART1_7,
0046 |                    Tx_Pin         => PB6,
0047 |                    Rx_Pin         => PB7);
0048 | 
0049 |    COM : Blocking.Serial_Port (Peripheral.Transceiver);
```
