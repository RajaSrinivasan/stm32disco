with Ada.Environment_Variables;
with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;
with Ada.Directories;
with Ada.Text_IO;
with GNAT.OS_Lib;

package body Sim is

   function Env (Name, Default : String) return String is
     (if Ada.Environment_Variables.Exists (Name)
      then Ada.Environment_Variables.Value (Name) else Default);

   function Disk_Name return String is (Env ("SIM_DISK", "sd.img"));
   function Flash_Name return String is (Env ("SIM_FLASH", "flash.bin"));

   procedure Load is
      F : File_Type;
   begin
      Flash := new Flash_Array'(others => 16#FF#);
      if Ada.Directories.Exists (Flash_Name) then
         Open (F, In_File, Flash_Name);
         Flash_Array'Read (Stream (F), Flash.all);
         Close (F);
      end if;
   end Load;

   procedure Save is
      F : File_Type;
   begin
      Create (F, Out_File, Flash_Name);
      Flash_Array'Write (Stream (F), Flash.all);
      Close (F);
   end Save;

   procedure Finish (Why : String; Status : Integer) is
   begin
      Save;
      Ada.Text_IO.Put_Line
        ("SIM:" & Why & ":erased_sectors=" & Erased_Sectors'Image
         & ":program_calls=" & Program_Calls'Image);
      GNAT.OS_Lib.OS_Exit (Status);
   end Finish;

begin
   Load;
   Power_Cut_At := Natural'Value (Env ("SIM_POWER_CUT_AFTER", "0"));
end Sim;
