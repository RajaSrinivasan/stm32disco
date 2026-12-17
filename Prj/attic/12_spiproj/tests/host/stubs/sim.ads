------------------------------------------------------------------------------
--  Host simulation of the board for the bootloader flow tests.
--
--  SIM_DISK   raw SD card image (512-byte sectors)       default sd.img
--  SIM_FLASH  1 MiB flash image, kept between runs       default flash.bin
--  SIM_POWER_CUT_AFTER  stop (as a power cut) after that many Program calls
--
--  The run ends with an exit status: 0 the bootloader jumped to the
--  application, 2 it halted (red LED), 3 simulated power cut.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;

package Sim is

   Flash_Base : constant Unsigned_32 := 16#0800_0000#;
   Flash_Size : constant Unsigned_32 := 16#0010_0000#;

   type Flash_Array is array (Unsigned_32 range 0 .. Flash_Size - 1)
     of Unsigned_8;
   Flash : access Flash_Array;

   Program_Calls  : Natural := 0;
   Power_Cut_At   : Natural := 0;   --  0 = never
   Erased_Sectors : Natural := 0;

   function Disk_Name return String;

   procedure Finish (Why : String; Status : Integer) with No_Return;
   --  Save the flash image, print Why, exit with Status

end Sim;
