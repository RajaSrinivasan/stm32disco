```{.ada .bg-beige #lst-patterns lst-cap="SPI2 pins, chip selects and bus configuration"}
File : spi_bus.adb

0010 |    SPI_Pins : constant GPIO_Points := (PB13, PB14, PB15);
0011 |    --  SCK, MISO, MOSI on SPI2, alternate function GPIO_AF_SPI2_5.
0012 | 
0013 |    SD_CS  : GPIO_Point renames PB12;
0014 |    BME_CS : GPIO_Point renames PD8;
0015 |    --  PB11 is USART3 RX for toolkit.datalogs in this repository, so the
0016 |    --  BME280 chip-select moved from PB11 (standalone spiproj) to PD8.
0017 | 
0018 |    SPI_Conf : SPI_Configuration :=
0019 |      (Direction           => D2Lines_FullDuplex,
0020 |       Mode                => Master,
0021 |       Data_Size           => HAL.SPI.Data_Size_8b,
0022 |       Clock_Polarity      => Low,     --  SPI Mode 0: CPOL = 0
0023 |       Clock_Phase         => P1Edge,  --  SPI Mode 0: CPHA = 0
0024 |       Slave_Management    => Software_Managed,  --  CS is a GPIO, not NSS
0025 |       Baud_Rate_Prescaler => BRP_128, --  modest rate for SD initialization
0026 |       First_Bit           => MSB,
0027 |       CRC_Poly            => 7);
0028 | 
0029 |    CS_Conf : constant GPIO_Port_Configuration :=
0030 |      (Mode        => Mode_Out,
0031 |       Resistors   => Pull_Up,
0032 |       Output_Type => Push_Pull,
0033 |       Speed       => Speed_25MHz);
0034 | 
0035 |    SPI_Pin_Conf : constant GPIO_Port_Configuration :=
0036 |      (Mode           => Mode_AF,
0037 |       Resistors      => Floating,
0038 |       AF_Output_Type => Push_Pull,
0039 |       AF_Speed       => Speed_50MHz,
0040 |       AF             => GPIO_AF_SPI2_5);
0041 | 
0042 |    ----------------
0043 |    -- Initialize --
0044 |    ----------------
0045 | 
0046 |    procedure Initialize is
0047 |    begin
0048 |       Enable_Clock (SPI_Pins);
0049 |       Enable_Clock (SD_CS);
0050 |       Enable_Clock (BME_CS);
0051 |       Enable_Clock (SPI_2);
0052 | 
0053 |       Configure_IO (SPI_Pins, SPI_Pin_Conf);
0054 | 
0055 |       Configure_IO (SD_CS,  CS_Conf);
0056 |       Configure_IO (BME_CS, CS_Conf);
0057 |       SD_CS.Set;   --  idle high
0058 |       BME_CS.Set;
0059 | 
0060 |       SPI_Conf.Baud_Rate_Prescaler := BRP_128;
0061 |       Disable (SPI_2);
0062 |       Configure (SPI_2, SPI_Conf);
0063 |       Enable (SPI_2);
0064 |    end Initialize;
```
