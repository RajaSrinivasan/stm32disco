--  Simulated STM32F407 flash: same sector map and rules as the real
--  FlashProg (erase only inside the application window, never a sector
--  that overlaps the bootloader, programming can only clear bits).

with Ada.Text_IO;
with Sim; use Sim;

package body FlashProg is

   Boot_O : constant Unsigned_32 := 16#0800_0000#;
   Boot_L : constant Unsigned_32 := 16#0001_0000#;
   App_O  : constant Unsigned_32 := 16#0801_0000#;
   App_L  : constant Unsigned_32 := 16#000F_0000#;

   function App_Origin return Unsigned_32 is (App_O);
   function App_Length return Unsigned_32 is (App_L);
   function Boot_Origin return Unsigned_32 is (Boot_O);
   function Boot_Length return Unsigned_32 is (Boot_L);

   type Sector is record
      Start : Unsigned_32;
      Size  : Unsigned_32;
   end record;

   Sectors : constant array (0 .. 11) of Sector :=
     ((16#0800_0000#, 16 * 1024), (16#0800_4000#, 16 * 1024),
      (16#0800_8000#, 16 * 1024), (16#0800_C000#, 16 * 1024),
      (16#0801_0000#, 64 * 1024), (16#0802_0000#, 128 * 1024),
      (16#0804_0000#, 128 * 1024), (16#0806_0000#, 128 * 1024),
      (16#0808_0000#, 128 * 1024), (16#080A_0000#, 128 * 1024),
      (16#080C_0000#, 128 * 1024), (16#080E_0000#, 128 * 1024));

   function In_App (From, Length : Unsigned_32) return Boolean is
     (Length > 0 and then From >= App_O and then From < App_O + App_L
      and then Length <= App_O + App_L - From);

   procedure Invalidate_Caches is null;

   function Byte_At (Address : Unsigned_32) return Unsigned_8 is
     (Flash (Address - Flash_Base));

   function Word_At (Address : Unsigned_32) return Unsigned_32 is
     (Unsigned_32 (Byte_At (Address))
      or Shift_Left (Unsigned_32 (Byte_At (Address + 1)), 8)
      or Shift_Left (Unsigned_32 (Byte_At (Address + 2)), 16)
      or Shift_Left (Unsigned_32 (Byte_At (Address + 3)), 24));

   procedure Erase
     (From    : Unsigned_32;
      Length  : Unsigned_32;
      Outcome : out Status) is
   begin
      if not In_App (From, Length) then
         Outcome := Rejected;
         return;
      end if;
      for S of Sectors loop
         if S.Start < From + Length and then S.Start + S.Size > From then
            if S.Start < Boot_O + Boot_L then
               Outcome := Rejected;   --  would touch the bootloader
               return;
            end if;
         end if;
      end loop;
      for S of Sectors loop
         if S.Start < From + Length and then S.Start + S.Size > From then
            for A in S.Start .. S.Start + S.Size - 1 loop
               Flash (A - Flash_Base) := 16#FF#;
            end loop;
            Erased_Sectors := Erased_Sectors + 1;
            Ada.Text_IO.Put_Line ("SIM:erase:" & S.Start'Image);
         end if;
      end loop;
      Outcome := OK;
   end Erase;

   procedure Begin_Program (Outcome : out Status) is
   begin
      Outcome := OK;
   end Begin_Program;

   procedure Program
     (Address : Unsigned_32;
      Data    : Bytes.Arr;
      Outcome : out Status) is
   begin
      if not In_App (Address, Data'Length) then
         Outcome := Rejected;
         return;
      end if;
      Program_Calls := Program_Calls + 1;
      if Power_Cut_At > 0 and then Program_Calls > Power_Cut_At then
         Finish ("POWER_CUT", 3);
      end if;
      for I in Data'Range loop
         declare
            A   : constant Unsigned_32 :=
              Address + Unsigned_32 (I - Data'First) - Flash_Base;
         begin
            if Flash (A) /= 16#FF# then
               Outcome := Failed;   --  programming over unerased flash
               return;
            end if;
            Flash (A) := Flash (A) and Data (I);
         end;
      end loop;
      Outcome := OK;
   end Program;

   procedure End_Program is null;

end FlashProg;
