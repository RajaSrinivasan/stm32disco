with Ada.Strings;       use Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces;        use Interfaces;

with Console;
with Demo_Vars;
with Flash_IF;
with Hex;
with Novram;
with toolkit;

package body Cmd is
   pragma SPARK_Mode (Off);
   use type Novram.Slot_Id;

   type Splitter is record
      Ptr : Integer := 0;
   end record;

   procedure Split
     (Line : String; Work : in out Splitter; From, To : out Integer)
   is
   begin
      if Work.Ptr > Line'Last then
         From := Line'Last + 1;
         To := -1;
         return;
      end if;
      while Work.Ptr <= Line'Last and then Line (Work.Ptr) = ' ' loop
         Work.Ptr := Work.Ptr + 1;
      end loop;
      if Work.Ptr > Line'Last then
         From := Line'Last + 1;
         To := -1;
         return;
      end if;
      From := Work.Ptr;
      while Work.Ptr <= Line'Last and then Line (Work.Ptr) /= ' ' loop
         Work.Ptr := Work.Ptr + 1;
      end loop;
      To := Work.Ptr - 1;
   end Split;

   function Trim_Image (Value : Float) return String is
     (Trim (Value'Image, Both));

   function Trim_Image (Value : Unsigned_32) return String is
     (Trim (Value'Image, Both));

   procedure Help is
   begin
      Console.Put_Line ("help                 this text");
      Console.Put_Line ("version              firmware banner");
      Console.Put_Line ("nv list              show every non-volatile variable");
      Console.Put_Line ("nv get <key>         CRC-checked read");
      Console.Put_Line ("nv set <key> <val>   write, CRC, persist");
      Console.Put_Line ("nv set pid <kp> <ki> write the Pid_Gains record");
      Console.Put_Line ("nv status            database header");
      Console.Put_Line ("nv verify            re-read every CRC");
      Console.Put_Line ("nv corrupt <key>     flip a payload bit in Flash");
      Console.Put_Line ("nv defaults          wipe both banks, restore defaults");
      Console.Put_Line ("nv dump              hex dump of the active bank header");
   end Help;

   function Slot_Image (Slot : Novram.Slot_Id) return String is
      Key : constant String := Novram.Key_Of (Slot);
   begin
      if Key = "oven_sp" then
         return Trim_Image (Demo_Vars.Oven_Setpoint.Value);
      elsif Key = "pid" then
         return Demo_Vars.Pid.Value'Image;
      elsif Key = "period_ms" then
         return Trim_Image (Demo_Vars.Sample_Period.Value);
      elsif Key = "heater_en" then
         return Demo_Vars.Heater_Enable.Value'Image;
      else
         return "(raw)";
      end if;
   end Slot_Image;

   procedure Print_Slot (Slot : Novram.Slot_Id) is
   begin
      Console.Put (Novram.Key_Of (Slot));
      Console.Put (" = ");
      Console.Put (Slot_Image (Slot));
      Console.Put ("  ");
      Console.Put (Novram.Status_Of (Slot)'Image);
      Console.Put ("  crc=");
      Console.Put_Line (Hex.Image (Novram.CRC_Of (Slot)));
   end Print_Slot;

   procedure List_All is
   begin
      for I in 1 .. Novram.Registered_Count loop
         Print_Slot (Novram.Slot_Id (I));
      end loop;
   end List_All;

   function Stamp_Image (S : Novram.Stamp) return String is
     (Trim (S.Year'Image, Both) & "-"
      & Trim (S.Month'Image, Both) & "-"
      & Trim (S.Day'Image, Both) & " "
      & Trim (S.Hour'Image, Both) & ":"
      & Trim (S.Minute'Image, Both) & ":"
      & Trim (S.Second'Image, Both));

   procedure Status is
      Db : constant Novram.Database_Info := Novram.Info;
   begin
      Console.Put ("database ");
      Console.Put_Line (Db.Name (1 .. Db.Name_Length));
      Console.Put ("design version");
      Console.Put_Line (Db.Version'Image);
      Console.Put ("flags");
      Console.Put_Line (Db.Flags'Image);
      Console.Put ("initialized ");
      Console.Put_Line (Stamp_Image (Db.Created));
      Console.Put ("last commit ");
      Console.Put_Line (Stamp_Image (Db.Last_Commit));
      Console.Put ("slots occupied");
      Console.Put (Db.Slots_Occupied'Image);
      Console.Put (" available");
      Console.Put_Line (Db.Slots_Available'Image);
      Console.Put ("contents crc ");
      Console.Put_Line (Hex.Image (Db.Contents_CRC));
      Console.Put ("sequence");
      Console.Put_Line (Db.Sequence'Image);
      Console.Put ("first boot ");
      Console.Put (Db.First_Boot'Image);
      Console.Put (" wiped ");
      Console.Put_Line (Db.Wiped'Image);
      Console.Put ("code flash ends at 0x");
      Console.Put_Line (Hex.Image (Flash_IF.Code_Flash_End));
      Console.Put ("novram 0x");
      Console.Put (Hex.Image (Flash_IF.Novram_Start));
      Console.Put (" .. 0x");
      Console.Put_Line (Hex.Image (Flash_IF.Novram_End));
      Console.Put ("active bank 0x");
      Console.Put_Line (Hex.Image (Novram.Active_Bank));
   end Status;

   procedure Dump is
      Addr : Unsigned_32 := Novram.Active_Bank;
   begin
      if Addr = 0 then
         Console.Put_Line ("no active bank");
         return;
      end if;
      for Row in 0 .. 7 loop
         Console.Put (Hex.Image (Addr));
         Console.Put (": ");
         for Col in 0 .. 7 loop
            Console.Put (Hex.Image (Flash_IF.Byte_At (Addr)));
            Console.Put (" ");
            Addr := Addr + 1;
         end loop;
         Console.New_Line;
      end loop;
   end Dump;

   procedure Get_Key (Key : String) is
      Slot : constant Novram.Slot_Id := Novram.Find (Key);
   begin
      if Slot = 0 then
         Console.Put_Line ("unknown key " & Key);
         return;
      end if;
      Print_Slot (Slot);
   end Get_Key;

   procedure Set_Key (Key, Value : String) is
      Slot : constant Novram.Slot_Id := Novram.Find (Key);
      Work : Splitter;
      From, To, From2, To2 : Integer;
   begin
      if Slot = 0 then
         Console.Put_Line ("unknown key " & Key);
         return;
      end if;
      if Key = "oven_sp" then
         Demo_Vars.Oven_Setpoint.Set (Float'Value (Value));
      elsif Key = "pid" then
         Work.Ptr := Value'First;
         Split (Value, Work, From, To);
         Split (Value, Work, From2, To2);
         if To < From or else To2 < From2 then
            Console.Put_Line ("usage: nv set pid <kp> <ki>");
            return;
         end if;
         Demo_Vars.Pid.Set
           ((Kp => Float'Value (Value (From .. To)),
             Ki => Float'Value (Value (From2 .. To2))));
      elsif Key = "period_ms" then
         Demo_Vars.Sample_Period.Set (Unsigned_32'Value (Value));
      elsif Key = "heater_en" then
         if Value = "1" or else Value = "true" or else Value = "TRUE" then
            Demo_Vars.Heater_Enable.Set (True);
         else
            Demo_Vars.Heater_Enable.Set (False);
         end if;
      else
         Console.Put_Line ("key is not writable from the CLI");
         return;
      end if;
      Print_Slot (Slot);
   exception
      when Constraint_Error =>
         Console.Put_Line ("bad value: " & Value);
   end Set_Key;

   procedure Nv (Line : String; Work : in out Splitter) is
      From, To : Integer;
      Sub, Key, Val : Integer;
      Sub_To, Key_To, Val_To : Integer;
   begin
      Split (Line, Work, From, To);
      if To < From then
         List_All;
         return;
      end if;
      Sub := From;
      Sub_To := To;
      if Line (Sub .. Sub_To) = "list" then
         List_All;
      elsif Line (Sub .. Sub_To) = "status" then
         Status;
      elsif Line (Sub .. Sub_To) = "verify" then
         Novram.Verify_All;
         List_All;
      elsif Line (Sub .. Sub_To) = "defaults" then
         Novram.Restore_Defaults;
         Console.Put_Line ("defaults restored");
         List_All;
      elsif Line (Sub .. Sub_To) = "dump" then
         Dump;
      elsif Line (Sub .. Sub_To) = "get" then
         Split (Line, Work, Key, Key_To);
         if Key_To < Key then
            Console.Put_Line ("usage: nv get <key>");
         else
            Get_Key (Line (Key .. Key_To));
         end if;
      elsif Line (Sub .. Sub_To) = "set" then
         Split (Line, Work, Key, Key_To);
         Split (Line, Work, Val, Val_To);
         if Key_To < Key or else Val_To < Val then
            Console.Put_Line ("usage: nv set <key> <value>");
         else
            Set_Key (Line (Key .. Key_To), Line (Val .. Val_To));
         end if;
      elsif Line (Sub .. Sub_To) = "corrupt" then
         Split (Line, Work, Key, Key_To);
         if Key_To < Key then
            Console.Put_Line ("usage: nv corrupt <key>");
         else
            declare
               Slot : constant Novram.Slot_Id :=
                 Novram.Find (Line (Key .. Key_To));
               Outcome : Novram.Flash_Status;
            begin
               if Slot = 0 then
                  Console.Put_Line ("unknown key");
               else
                  Novram.Corrupt (Slot, Outcome);
                  Console.Put_Line ("corrupt " & Outcome'Image);
                  Console.Put_Line
                    ("next get should report CRC_Error and the default");
               end if;
            end;
         end if;
      else
         Console.Put_Line ("unknown nv subcommand");
         Help;
      end if;
   end Nv;

   procedure Execute (Req : String) is
      Work : Splitter := (Ptr => Req'First);
      From, To : Integer;
   begin
      if Req'Length = 0 then
         return;
      end if;
      Split (Req, Work, From, To);
      if To < From then
         return;
      end if;
      if Req (From .. To) = "help" then
         Help;
      elsif Req (From .. To) = "version" then
         Console.Put ("12_novram ");
         Console.Put (toolkit.version_string);
         Console.Put (toolkit.bd);
         Console.New_Line;
      elsif Req (From .. To) = "nv" then
         Nv (Req, Work);
      else
         Console.Put_Line ("unknown command: " & Req);
         Help;
      end if;
   end Execute;

end Cmd;
