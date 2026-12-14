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
0060 |       -- The following gives a throughput approx 320 KHz. Higher data rates could be achieved by adjusting the Prescaler
0061 |       SPI_Conf.Baud_Rate_Prescaler := BRP_128;
0062 |       Disable (SPI_2);
0063 |       Configure (SPI_2, SPI_Conf);
0064 |       Enable (SPI_2);
0065 | 
0066 |    end Initialize;
0067 | 
0068 |    procedure Initialize_Cs(cs : access stm32.gpio.gpio_point) is
0069 |    begin
0070 |       Enable_Clock( cs.all );
0071 |       Configure_IO( cs.all , CS_Conf );
0072 |       cs.all.Set ;
0073 |    end Initialize_Cs ;
```
