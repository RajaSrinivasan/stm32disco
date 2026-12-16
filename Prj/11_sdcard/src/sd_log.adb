with STM32.Board; use STM32.Board;

-- codemd: begin segment=middleware caption="Middleware"
-- The Ada_Drivers_Library provides several middleware components including a file system
with File_IO; use File_IO;
with Filesystem.FAT;
-- codemd: end

with SD_SPI;
with SD_Volume;
WITH STM32.Board ; use STM32.Board ;
with toolkit.logs ; use toolkit.logs;

with stm32.Device ; use stm32.Device ;

package body SD_Log is
   pragma SPARK_Mode (Off);

   Card     : aliased SD_SPI.SD_Card;
   FAT_FS   : aliased Filesystem.FAT.FAT_Filesystem;
   Is_Ready : Boolean := False;

   procedure Initialize (Chip_Select : access stm32.gpio.gpio_point ; Result : out Status) is
      use type SD_SPI.SD_Status;
      Card_Status : SD_SPI.SD_Status;
      FS_Status   : Status_Code;
   begin
      Is_Ready := False;
      SD_SPI.Initialize (Card, Chip_Select , Card_Status);

      if Card_Status /= SD_SPI.OK then
         --Turn_On( Blue_LED );
         Result := Card_Failed;
         return;
      end if;

      FS_Status := SD_Volume.Mount (Card'Access, FAT_FS);
      if FS_Status /= OK then
         Result := Mount_Failed;
         return;
      end if;
      Is_Ready := True;
      Result := OK;
   end Initialize;

   function Ready return Boolean is (Is_Ready);

   function Write_All (File : File_Descriptor; Text : String) return Boolean
   is
      Written : File_Size;
   begin
      Written := Write (File, Text'Address, File_Size (Text'Length));
      return Written = File_Size (Text'Length);
   end Write_All;

   -- codemd: begin segment=sdappend caption="Append a row to WEATHER.CSV"
   procedure Append
     (Header    : String;
      Row       : String;
      Result    : out Status;
      File_Path : String := Path)
   is
      File   : File_Descriptor;
      Code   : Status_Code;
      Amount : File_Size := 0;
   begin
      if not Is_Ready then
         Result := Not_Ready;
         return;
      end if;

      Code := Open (File, File_Path, Read_Write);
      if Code /= OK then
         toolkit.logs.logger.Put_Line ("Code " & Code'Image , level => toolkit.logs.INFORMATIONAL, source => "APPEND");
         Result := Write_Failed;

         return;
      end if;

      if Size (File) = 0 then
         if not Write_All (File, Header) then
            Close (File);
            Result := Write_Failed;
            return;
         end if;
      else
         Code := Seek (File, From_End, Amount);
         if Code /= OK then
            Close (File);
            Result := Write_Failed;
            return;
         end if;
      end if;

      if not Write_All (File, Row) then
         Close (File);
         Result := Write_Failed;
         return;
      end if;

      Close (File);
      Result := OK;
   end Append;
   -- codemd: end

end SD_Log;
