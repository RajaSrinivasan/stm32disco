with Ada.Strings;       use Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces;        use Interfaces;

with Demo_Vars;
with toolkit.novram;
with Hex;
with toolkit.cli; use toolkit.cli;
with toolkit.cli.cmd;

package body Cmd is
   pragma SPARK_Mode (Off);
   use type toolkit.novram.Slot_Id;
   use type toolkit.novram.Slot_Status;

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
      Put_Line ("nv list              show every non-volatile variable");
      Put_Line ("nv get <key>         CRC-checked read");
      Put_Line ("nv set <key> <val>   write, CRC, persist");
      Put_Line ("nv set pid <kp> <ki> write the Pid_Gains record");
      Put_Line ("nv status            database header");
      Put_Line ("nv verify            re-read every CRC");
      Put_Line ("nv corrupt <key>     flip a payload bit in Flash");
      Put_Line ("nv defaults          wipe both banks, restore defaults");
      Put_Line ("nv dump              hex dump of the active bank header");
   end Help;

   procedure Report_Mismatch is
      Db : constant toolkit.novram.Database_Info := toolkit.novram.Info;
   begin
      Put_Line
        ("NOVRAM mismatch: stored version"
         & Db.Stored_Version'Image
         & " name "
         & Db.Stored_Name (1 .. Db.Stored_Name_Length)
         & " flags"
         & Db.Stored_Flags'Image
         & "; firmware expects version"
         & Db.Version'Image
         & " name "
         & Db.Name (1 .. Db.Name_Length)
         & " flags 0.");
      Put_Line
        ("Banks were not erased. Further NOVRAM operations fail until"
         & " nv defaults.");
   end Report_Mismatch;

   function Refuse_If_Mismatch return Boolean is
   begin
      if toolkit.novram.Mismatched then
         Report_Mismatch;
         return True;
      end if;
      return False;
   end Refuse_If_Mismatch;

   function Slot_Image (Slot : toolkit.novram.Slot_Id) return String is
      Key : constant String := toolkit.novram.Key_Of (Slot);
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

   procedure Print_Slot (Slot : toolkit.novram.Slot_Id) is
   begin
      Put (toolkit.novram.Key_Of (Slot));
      Put (" = ");
      Put (Slot_Image (Slot));
      Put ("  ");
      Put (toolkit.novram.Status_Of (Slot)'Image);
      Put ("  crc=");
      Put_Line (Hex.Image (toolkit.novram.CRC_Of (Slot)));
   end Print_Slot;

   procedure List_All is
   begin
      if Refuse_If_Mismatch then
         return;
      end if;
      for I in 1 .. toolkit.novram.Registered_Count loop
         Print_Slot (toolkit.novram.Slot_Id (I));
      end loop;
   end List_All;

   function Stamp_Image (S : toolkit.novram.Stamp) return String is
     (Trim (S.Year'Image, Both) & "-"
      & Trim (S.Month'Image, Both) & "-"
      & Trim (S.Day'Image, Both) & " "
      & Trim (S.Hour'Image, Both) & ":"
      & Trim (S.Minute'Image, Both) & ":"
      & Trim (S.Second'Image, Both));

   procedure Status is
      Db : constant toolkit.novram.Database_Info := toolkit.novram.Info;
   begin
      Put ("database ");
      Put_Line (Db.Name (1 .. Db.Name_Length));
      Put ("design version");
      Put_Line (Db.Version'Image);
      Put ("flags");
      Put_Line (Db.Flags'Image);
      Put ("initialized ");
      Put_Line (Stamp_Image (Db.Created));
      Put ("last commit ");
      Put_Line (Stamp_Image (Db.Last_Commit));
      Put ("slots occupied");
      Put (Db.Slots_Occupied'Image);
      Put (" available");
      Put_Line (Db.Slots_Available'Image);
      Put ("contents crc ");
      Put_Line (Hex.Image (Db.Contents_CRC));
      Put ("sequence");
      Put_Line (Db.Sequence'Image);
      Put ("first boot ");
      Put (Db.First_Boot'Image);
      Put (" wiped ");
      Put_Line (Db.Wiped'Image);
      Put ("mismatch ");
      Put_Line (Db.Mismatch'Image);
      if Db.Mismatch then
         Put ("mismatch bank 0x");
         Put_Line (Hex.Image (Db.Mismatch_Bank));
         Put ("stored name ");
         Put_Line (Db.Stored_Name (1 .. Db.Stored_Name_Length));
         Put ("stored version");
         Put_Line (Db.Stored_Version'Image);
         Put ("stored flags");
         Put_Line (Db.Stored_Flags'Image);
         Report_Mismatch;
      end if;
      Put ("code flash ends at 0x");
      Put_Line (Hex.Image (toolkit.novram.Code_Flash_End));
      Put ("novram 0x");
      Put (Hex.Image (toolkit.novram.Novram_Start));
      Put (" .. 0x");
      Put_Line (Hex.Image (toolkit.novram.Novram_End));
      Put ("active bank 0x");
      Put_Line (Hex.Image (toolkit.novram.Active_Bank));
   end Status;

   procedure Dump is
      Addr : Unsigned_32 := toolkit.novram.Active_Bank;
      Db   : constant toolkit.novram.Database_Info := toolkit.novram.Info;
   begin
      if Db.Mismatch then
         Addr := Db.Mismatch_Bank;
         Put_Line ("mismatch bank header (banks left intact)");
      end if;
      if Addr = 0 then
         Put_Line ("no active bank");
         return;
      end if;
      for Row in 0 .. 7 loop
         Put (Hex.Image (Addr));
         Put (": ");
         for Col in 0 .. 7 loop
            Put (Hex.Image (toolkit.novram.Byte_At (Addr)));
            Put (" ");
            Addr := Addr + 1;
         end loop;
         New_Line;
      end loop;
   end Dump;

   procedure Get_Key (Key : String) is
      Slot : constant toolkit.novram.Slot_Id := toolkit.novram.Find (Key);
   begin
      if Refuse_If_Mismatch then
         return;
      end if;
      if Slot = 0 then
         Put_Line ("unknown key " & Key);
         return;
      end if;
      Print_Slot (Slot);
   end Get_Key;

   procedure Set_Key (Key, Value : String) is
      Slot : constant toolkit.novram.Slot_Id := toolkit.novram.Find (Key);
      Work : Splitter;
      From, To, From2, To2 : Integer;
   begin
      if Refuse_If_Mismatch then
         return;
      end if;
      if Slot = 0 then
         Put_Line ("unknown key " & Key);
         return;
      end if;
      if Key = "oven_sp" then
         Demo_Vars.Oven_Setpoint.Set (Float'Value (Value));
      elsif Key = "pid" then
         Work.Ptr := Value'First;
         Split (Value, Work, From, To);
         Split (Value, Work, From2, To2);
         if To < From or else To2 < From2 then
            Put_Line ("usage: nv set pid <kp> <ki>");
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
         Put_Line ("key is not writable from the CLI");
         return;
      end if;
      if toolkit.novram.Status_Of (Slot) = toolkit.novram.Mismatch then
         Report_Mismatch;
         return;
      end if;
      Print_Slot (Slot);
   exception
      when Constraint_Error =>
         Put_Line ("bad value: " & Value);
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
         if Refuse_If_Mismatch then
            return;
         end if;
         toolkit.novram.Verify_All;
         List_All;
      elsif Line (Sub .. Sub_To) = "defaults" then
         toolkit.novram.Restore_Defaults;
         Put_Line ("defaults restored");
         List_All;
      elsif Line (Sub .. Sub_To) = "dump" then
         Dump;
      elsif Line (Sub .. Sub_To) = "get" then
         Split (Line, Work, Key, Key_To);
         if Key_To < Key then
            Put_Line ("usage: nv get <key>");
         else
            Get_Key (Line (Key .. Key_To));
         end if;
      elsif Line (Sub .. Sub_To) = "set" then
         Split (Line, Work, Key, Key_To);
         Split (Line, Work, Val, Val_To);
         if Key_To < Key or else Val_To < Val then
            Put_Line ("usage: nv set <key> <value>");
         else
            Set_Key (Line (Key .. Key_To), Line (Val .. Val_To));
         end if;
      elsif Line (Sub .. Sub_To) = "corrupt" then
         Split (Line, Work, Key, Key_To);
         if Key_To < Key then
            Put_Line ("usage: nv corrupt <key>");
         elsif Refuse_If_Mismatch then
            return;
         else
            declare
               Slot : constant toolkit.novram.Slot_Id :=
                 toolkit.novram.Find (Line (Key .. Key_To));
               Outcome : toolkit.novram.Flash_Status;
            begin
               if Slot = 0 then
                  Put_Line ("unknown key");
               else
                  toolkit.novram.Corrupt (Slot, Outcome);
                  Put_Line ("corrupt " & Outcome'Image);
                  Put_Line
                    ("next get should report CRC_Error and the default");
               end if;
            end;
         end if;
      else
         Put_Line ("unknown nv subcommand");
         Help;
      end if;
   end Nv;

   procedure Execute (Req : String) is
      Work : Splitter := (Ptr => Req'First);
      From, To : Integer;
   begin
      if Req'Length = 0 then
         toolkit.cli.cmd.Execute (Req);
         return;
      end if;
      Split (Req, Work, From, To);
      if To < From then
         toolkit.cli.cmd.Execute (Req);
         return;
      end if;
      if Req (From .. To) = "nv" then
         Nv (Req, Work);
      elsif Req (From .. To) = "help" then
         toolkit.cli.cmd.Execute (Req);
         Help;
      else
         --  Toolkit commands (version, date, time, ...) stay available.
         --  toolkit.cli.Service_Type is not used: it always dispatches to
         --  toolkit.cli.cmd.Execute, which does not know the nv commands.
         toolkit.cli.cmd.Execute (Req);
      end if;
   end Execute;

end Cmd;
