with STM32.SPI;
with STM32.GPIO ; use STM32.GPIO ;
package toolkit.spi is

------------------------------------------------------------------------------
--  SPI2 shared bus for an STM32F4 Discovery (STM32F407VG) board:
--    PB13 = SCK, PB14 = MISO, PB15 = MOSI  (GPIO_AF_SPI2_5)
--
------------------------------------------------------------------------------

   procedure Initialize;
   --  Enable clocks, configure the SPI2 pins as AF5, configure PB12 and
   --  PD8 as push-pull outputs and drive them high, then bring SPI2 up as
   --  a Mode-0 master, 8-bit, MSB first, software-managed NSS, with
   --  Baud_Rate_Prescaler BRP_128 (a modest rate suitable for SD card
   --  initialization: about 328 kHz when APB1 is 42 MHz).
   
   procedure Initialize_Cs(cs : access stm32.gpio.gpio_point) ;

   procedure Set_Prescaler (Prescaler : STM32.SPI.SPI_Baud_Rate_Prescaler);
   --  Change only the SPI2 baud prescaler. STM32.SPI has no dedicated
   --  baud-change primitive, so this disables the port, calls
   --  STM32.SPI.Configure with the existing Mode-0 master settings and the
   --  new prescaler, then re-enables the port.
   procedure Select_Device (pt : in out GPIO_Point) ;
   procedure Deselect_Device (pt : in out GPIO_Point) ;  

end toolkit.spi ;