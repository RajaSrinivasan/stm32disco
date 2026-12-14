```{.ada .bg-beige #lst-patterns lst-cap="SPI2 pins, chip selects and bus configuration"}
File : toolkit-spi.adb

0012 |    SPI_Pins : constant GPIO_Points := (PB13, PB14, PB15);
0013 |    --  SCK, MISO, MOSI on SPI2, alternate function GPIO_AF_SPI2_5.
0014 | 
0015 |    SPI_Conf : SPI_Configuration :=
0016 |      (Direction           => D2Lines_FullDuplex,
0017 |       Mode                => Master,
0018 |       Data_Size           => HAL.SPI.Data_Size_8b,
0019 |       Clock_Polarity      => Low,     --  SPI Mode 0: CPOL = 0
0020 |       Clock_Phase         => P1Edge,  --  SPI Mode 0: CPHA = 0
0021 |       Slave_Management    => Software_Managed,  --  CS is a GPIO, not NSS
0022 |       Baud_Rate_Prescaler => BRP_128, --  modest rate for SD initialization
0023 |       First_Bit           => MSB,
0024 |       CRC_Poly            => 7);
0025 | 
0026 |    -- Chip Select pins use this configuration
0027 | 
0028 |    CS_Conf : constant GPIO_Port_Configuration :=
0029 |      (Mode        => Mode_Out,
0030 |       Resistors   => Pull_Up,
0031 |       Output_Type => Push_Pull,
0032 |       Speed       => Speed_25MHz);
0033 | 
0034 |    -- MISO pin uses this configuration
0035 |    MISO_Pin_Conf : constant GPIO_Port_Configuration :=
0036 |    (Mode           => Mode_AF,
0037 |       Resistors      => Pull_Up,
0038 |       AF_Output_Type => Push_Pull,
0039 |       AF_Speed       => Speed_50MHz,
0040 |       AF             => GPIO_AF_SPI2_5);
0041 | 
0042 |    -- Other pins - SCK, MOSI pins use this configuration
0043 |    SPI_Pin_Conf : constant GPIO_Port_Configuration :=
0044 |      (Mode           => Mode_AF,
0045 |       Resistors      => Floating,
0046 |       AF_Output_Type => Push_Pull,
0047 |       AF_Speed       => Speed_50MHz,
0048 |       AF             => GPIO_AF_SPI2_5);
```
