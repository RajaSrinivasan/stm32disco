--  Simulated microSD card: a raw image file of 512-byte blocks.
with Ada.Direct_IO;
with Ada.Directories;
with Sim;

package body SDCard is

   package Block_IO is new Ada.Direct_IO (Block);
   use Block_IO;

   F      : File_Type;
   Opened : Boolean := False;

   function Init return Boolean is
   begin
      if not Ada.Directories.Exists (Sim.Disk_Name) then
         return False;
      end if;
      Open (F, Inout_File, Sim.Disk_Name);
      Opened := True;
      return True;
   end Init;

   function Read (LBA : Unsigned_32; Data : out Block) return Boolean is
   begin
      Data := (others => 0);
      if not Opened or else Count (LBA) + 1 > Size (F) then
         return False;
      end if;
      Read (F, Data, Positive_Count (Count (LBA) + 1));
      return True;
   end Read;

   function Write (LBA : Unsigned_32; Data : Block) return Boolean is
   begin
      if not Opened or else Count (LBA) + 1 > Size (F) then
         return False;
      end if;
      Write (F, Data, Positive_Count (Count (LBA) + 1));
      Flush (F);
      return True;
   end Write;

end SDCard;
