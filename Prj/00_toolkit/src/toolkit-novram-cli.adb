with Ada.Strings;       use Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Interfaces;        use Interfaces;
with System.Storage_Elements; use System.Storage_Elements;

with Hex;
with toolkit.cli; use toolkit.cli;
with toolkit.cli.cmd;

package body toolkit.novram.cli is
   pragma SPARK_Mode (Off);
   use type toolkit.novram.Slot_Id;
   use type toolkit.novram.Slot_Status;
   use type toolkit.novram.Value_Kind;
   use type toolkit.novram.Slot_Image_Fn;
   use type toolkit.novram.Slot_Parse_Fn;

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

   procedure Rest_Of_Line
     (Line : String; After : Integer; From, To : out Integer)
   is
   begin
      From := After + 1;
      if Line'Length = 0 then
         To := -1;
         return;
      end if;
      while From <= Line'Last and then Line (From) = ' ' loop
         From := From + 1;
      end loop;
      To := Line'Last;
      while To >= From and then Line (To) = ' ' loop
         To := To - 1;
      end loop;
   end Rest_Of_Line;

   function Trim_Image (Value : Float) return String is
     (Trim (Value'Image, Both));

   function Trim_Image (Value : Unsigned_32) return String is
     (Trim (Value'Image, Both));

   function Trim_Image (Value : Integer_32) return String is
     (Trim (Value'Image, Both));

   procedure Put_Help is
   begin
      Put_Line ("nv list              show every non-volatile variable");
      Put_Line ("nv get <key>         CRC-checked read");
      Put_Line ("nv set <key> <val>   write, CRC, persist");
      Put_Line ("nv set <key> <fields> write a record as packed fields");
      Put_Line ("nv status            database header");
      Put_Line ("nv verify            re-read every CRC");
      Put_Line ("nv corrupt <key>     flip a payload bit in Flash");
      Put_Line ("nv defaults          wipe both banks, restore defaults");
      Put_Line ("nv dump              hex dump of the active bank header");
      Put_Line ("nv help              show this list");
   end Put_Help;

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

   procedure Load_Payload
     (Slot    : Slot_Id;
      Bytes   : out Storage_Array;
      Length  : out Natural;
      Outcome : out Slot_Status)
   is
      Need : constant Natural := Payload_Length (Slot);
   begin
      Length := Need;
      Bytes := (others => 0);
      Outcome := Uninitialized;
      if Need = 0 or else Need > Max_Payload then
         return;
      end if;
      declare
         Dest : aliased Storage_Array (1 .. Storage_Offset (Need));
         for Dest'Address use Bytes'Address;
      begin
         Recall (Slot, Dest'Address, Need, Outcome);
      end;
   end Load_Payload;

   function Hex_Image
     (Bytes : Storage_Array; Length : Natural) return String
   is
      Text : String (1 .. Length * 2);
      Pos  : Natural := 1;
   begin
      if Length = 0 then
         return "";
      end if;
      for I in 0 .. Length - 1 loop
         Text (Pos .. Pos + 1) :=
           Hex.Image (Bytes (Bytes'First + Storage_Offset (I)));
         Pos := Pos + 2;
      end loop;
      return Text;
   end Hex_Image;

   function Packed_Float_Image
     (Bytes : Storage_Array; Length : Natural) return String
   is
      Count : constant Natural := Length / 4;
      Text  : String (1 .. Count * 16);
      Used  : Natural := 0;
   begin
      for I in 0 .. Count - 1 loop
         declare
            Value : aliased Float;
            Src   : Storage_Array (1 .. 4);
            for Src'Address use Value'Address;
            Piece : String (1 .. 16);
            Piece_Len : Natural;
         begin
            Src :=
              Bytes
                (Bytes'First + Storage_Offset (I * 4)
                 .. Bytes'First + Storage_Offset (I * 4 + 3));
            declare
               Img : constant String := Trim_Image (Value);
            begin
               Piece_Len := Img'Length;
               Piece (1 .. Piece_Len) := Img;
            end;
            if Used > 0 then
               Used := Used + 1;
               Text (Used) := ' ';
            end if;
            Text (Used + 1 .. Used + Piece_Len) := Piece (1 .. Piece_Len);
            Used := Used + Piece_Len;
         end;
      end loop;
      return Text (1 .. Used);
   end Packed_Float_Image;

   function Slot_Image (Slot : Slot_Id) return String is
      Bytes   : aliased Storage_Array (1 .. Max_Payload)
        with Alignment => Standard'Maximum_Alignment;
      Length  : Natural;
      Outcome : Slot_Status;
      Printer : constant Slot_Image_Fn := Image_Fn (Slot);
   begin
      Load_Payload (Slot, Bytes, Length, Outcome);
      if Printer /= null then
         declare
            Text : constant String := Printer (Slot);
         begin
            if Kind_Of (Slot) = Kind_Float
              or else Kind_Of (Slot) = Kind_U32
              or else Kind_Of (Slot) = Kind_I32
            then
               return Trim (Text, Both);
            end if;
            return Text;
         end;
      end if;
      case Kind_Of (Slot) is
         when Kind_Float =>
            if Length = 4 then
               declare
                  Value : aliased Float;
                  Src   : Storage_Array (1 .. 4);
                  for Src'Address use Value'Address;
               begin
                  Src := Bytes (1 .. 4);
                  return Trim_Image (Value);
               end;
            end if;
         when Kind_U32 =>
            if Length = 4 then
               declare
                  Value : aliased Unsigned_32;
                  Src   : Storage_Array (1 .. 4);
                  for Src'Address use Value'Address;
               begin
                  Src := Bytes (1 .. 4);
                  return Trim_Image (Value);
               end;
            end if;
         when Kind_I32 =>
            if Length = 4 then
               declare
                  Value : aliased Integer_32;
                  Src   : Storage_Array (1 .. 4);
                  for Src'Address use Value'Address;
               begin
                  Src := Bytes (1 .. 4);
                  return Trim_Image (Value);
               end;
            end if;
         when Kind_Bool =>
            if Length = 1 then
               declare
                  Value : aliased Boolean;
                  Src   : Storage_Array (1 .. 1);
                  for Src'Address use Value'Address;
               begin
                  Src := Bytes (1 .. 1);
                  return Value'Image;
               end;
            end if;
         when Kind_Record =>
            if Length >= 4 and then Length mod 4 = 0 then
               return Packed_Float_Image (Bytes, Length);
            end if;
         when Kind_Raw =>
            null;
      end case;
      return Hex_Image (Bytes, Length);
   end Slot_Image;

   procedure Print_Slot (Slot : Slot_Id) is
   begin
      Put (Key_Of (Slot));
      Put (" = ");
      Put (Slot_Image (Slot));
      Put ("  ");
      Put (Status_Of (Slot)'Image);
      Put ("  crc=");
      Put_Line (Hex.Image (CRC_Of (Slot)));
   end Print_Slot;

   procedure List_All is
   begin
      if Refuse_If_Mismatch then
         return;
      end if;
      for I in 1 .. Registered_Count loop
         Print_Slot (Slot_Id (I));
      end loop;
   end List_All;

   function Stamp_Image (S : Stamp) return String is
     (Trim (S.Year'Image, Both) & "-"
      & Trim (S.Month'Image, Both) & "-"
      & Trim (S.Day'Image, Both) & " "
      & Trim (S.Hour'Image, Both) & ":"
      & Trim (S.Minute'Image, Both) & ":"
      & Trim (S.Second'Image, Both));

   procedure Status is
      Db : constant Database_Info := Info;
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
      Put_Line (Hex.Image (Code_Flash_End));
      Put ("novram 0x");
      Put (Hex.Image (Novram_Start));
      Put (" .. 0x");
      Put_Line (Hex.Image (Novram_End));
      Put ("active bank 0x");
      Put_Line (Hex.Image (Active_Bank));
   end Status;

   procedure Dump is
      Addr : Unsigned_32 := Active_Bank;
      Db   : constant Database_Info := Info;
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
            Put (Hex.Image (Byte_At (Addr)));
            Put (" ");
            Addr := Addr + 1;
         end loop;
         New_Line;
      end loop;
   end Dump;

   procedure Get_Key (Key : String) is
      Slot : constant Slot_Id := Find (Key);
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

   function Is_Hex (Text : String) return Boolean is
   begin
      if Text'Length = 0 or else Text'Length mod 2 /= 0 then
         return False;
      end if;
      for C of Text loop
         if C not in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F' then
            return False;
         end if;
      end loop;
      return True;
   end Is_Hex;

   procedure Parse_Hex
     (Text    : String;
      Bytes   : out Storage_Array;
      Length  : Natural;
      Success : out Boolean)
   is
   begin
      Bytes := (others => 0);
      Success := False;
      if not Is_Hex (Text) or else Text'Length /= Length * 2 then
         return;
      end if;
      for I in 0 .. Length - 1 loop
         declare
            Octet : constant Interfaces.Unsigned_8 :=
              Hex.Value
                (Text (Text'First + I * 2 .. Text'First + I * 2 + 1));
         begin
            Bytes (Bytes'First + Storage_Offset (I)) := Storage_Element (Octet);
         end;
      end loop;
      Success := True;
   end Parse_Hex;

   procedure Parse_Packed_Floats
     (Text    : String;
      Bytes   : out Storage_Array;
      Length  : Natural;
      Success : out Boolean)
   is
      Work     : Splitter := (Ptr => Text'First);
      From, To : Integer;
      Count    : Natural := 0;
      Need     : constant Natural := Length / 4;
   begin
      Bytes := (others => 0);
      Success := False;
      if Length = 0 or else Length mod 4 /= 0 then
         return;
      end if;
      loop
         Split (Text, Work, From, To);
         exit when To < From;
         if Count = Need then
            return;
         end if;
         declare
            Value : aliased Float := Float'Value (Text (From .. To));
            Src   : Storage_Array (1 .. 4);
            for Src'Address use Value'Address;
         begin
            Bytes
              (Bytes'First + Storage_Offset (Count * 4)
               .. Bytes'First + Storage_Offset (Count * 4 + 3)) := Src;
         end;
         Count := Count + 1;
      end loop;
      Success := Count = Need;
   exception
      when Constraint_Error =>
         Success := False;
   end Parse_Packed_Floats;

   procedure Commit_Bytes
     (Slot  : Slot_Id;
      Bytes : Storage_Array;
      Key   : String)
   is
      Outcome : Slot_Status;
      Length  : constant Natural := Payload_Length (Slot);
   begin
      Commit_Value (Slot, Bytes'Address, Length, Outcome);
      if Outcome = Mismatch or else Status_Of (Slot) = Mismatch then
         Report_Mismatch;
         return;
      end if;
      if Outcome = Persist_Failed then
         Put_Line ("persist failed for " & Key);
         return;
      end if;
      Print_Slot (Slot);
   end Commit_Bytes;

   procedure Set_Key (Key, Value : String) is
      Slot    : constant Slot_Id := Find (Key);
      Bytes   : aliased Storage_Array (1 .. Max_Payload)
        with Alignment => Standard'Maximum_Alignment;
      Length  : Natural;
      Parser  : constant Slot_Parse_Fn := Parse_Fn (Slot);
      Ok      : Boolean := False;
   begin
      if Refuse_If_Mismatch then
         return;
      end if;
      if Slot = 0 then
         Put_Line ("unknown key " & Key);
         return;
      end if;
      Length := Payload_Length (Slot);
      Bytes := (others => 0);

      if Parser /= null then
         Parser (Slot, Value, Ok);
         if Ok then
            if Status_Of (Slot) = Mismatch then
               Report_Mismatch;
               return;
            end if;
            Print_Slot (Slot);
            return;
         end if;
      end if;

      case Kind_Of (Slot) is
         when Kind_Float =>
            if Length = 4 then
               declare
                  Parsed : aliased Float := Float'Value (Value);
                  Src    : Storage_Array (1 .. 4);
                  for Src'Address use Parsed'Address;
               begin
                  Bytes (1 .. 4) := Src;
                  Ok := True;
               end;
            end if;
         when Kind_U32 =>
            if Length = 4 then
               declare
                  Parsed : aliased Unsigned_32 := Unsigned_32'Value (Value);
                  Src    : Storage_Array (1 .. 4);
                  for Src'Address use Parsed'Address;
               begin
                  Bytes (1 .. 4) := Src;
                  Ok := True;
               end;
            end if;
         when Kind_I32 =>
            if Length = 4 then
               declare
                  Parsed : aliased Integer_32 := Integer_32'Value (Value);
                  Src    : Storage_Array (1 .. 4);
                  for Src'Address use Parsed'Address;
               begin
                  Bytes (1 .. 4) := Src;
                  Ok := True;
               end;
            end if;
         when Kind_Bool =>
            if Length = 1 then
               declare
                  Parsed : aliased Boolean;
                  Src    : Storage_Array (1 .. 1);
                  for Src'Address use Parsed'Address;
               begin
                  if Value = "1"
                    or else Value = "true"
                    or else Value = "TRUE"
                  then
                     Parsed := True;
                  else
                     Parsed := False;
                  end if;
                  Bytes (1 .. 1) := Src;
                  Ok := True;
               end;
            end if;
         when Kind_Record =>
            Parse_Packed_Floats (Value, Bytes, Length, Ok);
            if not Ok then
               Parse_Hex (Value, Bytes, Length, Ok);
            end if;
         when Kind_Raw =>
            Parse_Hex (Value, Bytes, Length, Ok);
      end case;

      if not Ok then
         Put_Line ("bad value: " & Value);
         return;
      end if;
      Commit_Bytes (Slot, Bytes, Key);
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
      elsif Line (Sub .. Sub_To) = "help" then
         Put_Help;
      elsif Line (Sub .. Sub_To) = "status" then
         Status;
      elsif Line (Sub .. Sub_To) = "verify" then
         if Refuse_If_Mismatch then
            return;
         end if;
         Verify_All;
         List_All;
      elsif Line (Sub .. Sub_To) = "defaults" then
         Restore_Defaults;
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
         Rest_Of_Line (Line, Key_To, Val, Val_To);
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
               Slot : constant Slot_Id := Find (Line (Key .. Key_To));
               Outcome : Flash_Status;
            begin
               if Slot = 0 then
                  Put_Line ("unknown key");
               else
                  Corrupt (Slot, Outcome);
                  Put_Line ("corrupt " & Outcome'Image);
                  Put_Line
                    ("next get should report CRC_Error and the default");
               end if;
            end;
         end if;
      else
         Put_Line ("unknown nv subcommand");
         Put_Help;
      end if;
   end Nv;

   procedure Execute (Line : String) is
      Work : Splitter := (Ptr => Line'First);
      From, To : Integer;
   begin
      if Line'Length = 0 then
         Put_Help;
         return;
      end if;
      Split (Line, Work, From, To);
      if To < From then
         Put_Help;
         return;
      end if;
      Nv (Line, Work);
   end Execute;

   function Register return Boolean is
   begin
      return
        toolkit.cli.cmd.Register
          (Name   => "nv",
           Help   => "nv list|get|set|status|verify|corrupt|defaults|dump",
           Action => Execute'Access);
   end Register;

end toolkit.novram.cli;
