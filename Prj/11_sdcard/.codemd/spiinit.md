```{.ada .bg-beige #lst-patterns lst-cap="SPI and Chip Select initializations"}
File : toolkit-spi.adb

0052 |    procedure Initialize is
0053 |    begin
0054 |       Enable_Clock (GPIO_B) ;
0055 |       Enable_Clock (SPI_Pins);
0056 |       Enable_Clock (SPI_2);
0057 | 
0058 |       Configure_IO (PB13 & PB15, SPI_Pin_Conf);
0059 |       Configure_IO (PB14, MISO_Pin_Conf);
0060 |       -- The following gives a throughput approx 320 KHz. 
0061 |       -- Higher data rates could be achieved by adjusting the Prescaler
0062 |       SPI_Conf.Baud_Rate_Prescaler := BRP_128;
0063 |       Disable (SPI_2);
0064 |       Configure (SPI_2, SPI_Conf);
0065 |       Enable (SPI_2);
0066 | 
0067 |    end Initialize;
0068 | 
0069 |    procedure Initialize_Cs(cs : access stm32.gpio.gpio_point) is
0070 |    begin
0071 |       Enable_Clock( cs.all );
0072 |       Configure_IO( cs.all , CS_Conf );
0073 |       cs.all.Set ;
0074 |    end Initialize_Cs ;
```
