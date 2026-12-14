

with HAL.SPI;

with STM32.Device; use STM32.Device;
with STM32.GPIO;   use STM32.GPIO;
with STM32.SPI;    use STM32.SPI;

package body toolkit.spi is

   -- codemd: begin segment=spienv caption="SPI2 pins, chip selects and bus configuration"
   SPI_Pins : constant GPIO_Points := (PB13, PB14, PB15);
   --  SCK, MISO, MOSI on SPI2, alternate function GPIO_AF_SPI2_5.

   SPI_Conf : SPI_Configuration :=
     (Direction           => D2Lines_FullDuplex,
      Mode                => Master,
      Data_Size           => HAL.SPI.Data_Size_8b,
      Clock_Polarity      => Low,     --  SPI Mode 0: CPOL = 0
      Clock_Phase         => P1Edge,  --  SPI Mode 0: CPHA = 0
      Slave_Management    => Software_Managed,  --  CS is a GPIO, not NSS
      Baud_Rate_Prescaler => BRP_128, --  modest rate for SD initialization
      First_Bit           => MSB,
      CRC_Poly            => 7);

   -- Chip Select pins use this configuration

   CS_Conf : constant GPIO_Port_Configuration :=
     (Mode        => Mode_Out,
      Resistors   => Pull_Up,
      Output_Type => Push_Pull,
      Speed       => Speed_25MHz);

   -- MISO pin uses this configuration
   MISO_Pin_Conf : constant GPIO_Port_Configuration :=
   (Mode           => Mode_AF,
      Resistors      => Pull_Up,
      AF_Output_Type => Push_Pull,
      AF_Speed       => Speed_50MHz,
      AF             => GPIO_AF_SPI2_5);

   -- Other pins - SCK, MOSI pins use this configuration
   SPI_Pin_Conf : constant GPIO_Port_Configuration :=
     (Mode           => Mode_AF,
      Resistors      => Floating,
      AF_Output_Type => Push_Pull,
      AF_Speed       => Speed_50MHz,
      AF             => GPIO_AF_SPI2_5);
   -- codemd: end

  -- codemd: begin segment=spiinit caption="SPI and Chip Select initializations"
   procedure Initialize is
   begin
      Enable_Clock (GPIO_B) ;
      Enable_Clock (SPI_Pins);
      Enable_Clock (SPI_2);

      Configure_IO (PB13 & PB15, SPI_Pin_Conf);
      Configure_IO (PB14, MISO_Pin_Conf);
      -- The following gives a throughput approx 320 KHz. Higher data rates could be achieved by adjusting the Prescaler
      SPI_Conf.Baud_Rate_Prescaler := BRP_128;
      Disable (SPI_2);
      Configure (SPI_2, SPI_Conf);
      Enable (SPI_2);

   end Initialize;

   procedure Initialize_Cs(cs : access stm32.gpio.gpio_point) is
   begin
      Enable_Clock( cs.all );
      Configure_IO( cs.all , CS_Conf );
      cs.all.Set ;
   end Initialize_Cs ;
   -- codemd: end

   procedure Set_Prescaler (Prescaler : SPI_Baud_Rate_Prescaler) is
   begin
      SPI_Conf.Baud_Rate_Prescaler := Prescaler;
      Disable (SPI_2);
      Configure (SPI_2, SPI_Conf);
      Enable (SPI_2);
   end Set_Prescaler;

   -- codemd: begin segment=seldesel caption="Select and Deselect a device"
   procedure Select_Device (pt : in out GPIO_Point) is
   begin
      Clear(pt) ;
   end Select_Device;

   procedure Deselect_Device (pt : in out GPIO_Point) is
   begin
      Set(pt) ;
   end Deselect_Device;
   -- codemd: end

end toolkit.spi ;
