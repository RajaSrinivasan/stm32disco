------------------------------------------------------------------------------
--  CSV logging to a file on the microSD card (SPI2, chip-select PB12).
--  The default file is WEATHER.CSV; Append takes another path when given.
--
--  Mounting is SD_Volume.Mount: the first FAT partition, or LBA 0 when
--  the card has no MBR, registered with File_IO as "sd".
--
--  File_IO has no append mode, so each row opens the file Read_Write
--  (creating it when missing), writes the header when the file is empty,
--  otherwise seeks to the end, writes the row and closes. Close flushes
--  the data and the directory entry, so a power cut loses at most the
--  row being written.
------------------------------------------------------------------------------
with stm32.gpio; use stm32.gpio;
package SD_Log is
   pragma SPARK_Mode (Off);

   Path : constant String := "/sd/WEATHER.CSV";

   type Status is (OK, Card_Failed, Mount_Failed, Write_Failed, Not_Ready);

   --  Initialize the card (SPI_Bus must already be initialized) and mount it
   procedure Initialize (Chip_Select : access stm32.gpio.gpio_point ; Result : out Status);

   function Ready return Boolean;

   --  Append one row. Header is written first when the file is empty.
   procedure Append
     (Header    : String;
      Row       : String;
      Result    : out Status;
      File_Path : String := Path);

end SD_Log;
