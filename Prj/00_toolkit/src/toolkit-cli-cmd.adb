with HAL; use HAL;
with HAL.I2C;
with System.Storage_Elements;
with hex; use hex;
with toolkit.rng;
with toolkit.crc;
with toolkit.rtclsi;
with toolkit.i2c;
with toolkit.memmap;
with Ada.Real_Time;
with System;

package body toolkit.cli.cmd is
   pragma SPARK_Mode (Off);

   type SplitterType is record
      length : Integer := 0;
      ptr    : Integer := 0;
   end record;

   procedure Split
     (cmd : String; work : in out SplitterType; from, to : out Integer) is
   begin
      if work.ptr > cmd'last then
         from := cmd'last + 1;
         to := -1;
         return;
      end if;

      while work.ptr <= cmd'last and then cmd (work.ptr) = ' ' loop
         work.ptr := work.ptr + 1;
      end loop;

      for c in work.ptr .. cmd'last loop
         if cmd (c) = ' ' then
            from := work.ptr;
            to := c - 1;
            work.ptr := c + 1;
            return;
         elsif c = cmd'last then
            from := work.ptr;
            to := c;
            work.ptr := c + 1;
            return;
         end if;
      end loop;
      -- Should never get here
      from := cmd'last + 1;
      to := 0;
   end Split;

   procedure Next_Token
     (Line   : String;
      Cursor : in out Integer;
      From   : out Integer;
      To     : out Integer)
   is
      Work : SplitterType := (length => Line'Length, ptr => Cursor);
   begin
      Split (Line, Work, From, To);
      Cursor := Work.ptr;
   end Next_Token;

   function Is_Builtin (Name : String) return Boolean is
   begin
      return
        Name = "help"
        or else Name = "version"
        or else Name = "random"
        or else Name = "date"
        or else Name = "time"
        or else Name = "led"
        or else Name = "crc"
        or else Name = "i2c"
        or else Name = "memuse"
        or else Name = "memcrc";
   end Is_Builtin;

   function Has_Space (Text : String) return Boolean is
   begin
      for C of Text loop
         if C = ' ' then
            return True;
         end if;
      end loop;
      return False;
   end Has_Space;

   subtype Name_String is String (1 .. Max_Command_Name);
   subtype Help_String is String (1 .. Max_Command_Help);

   type Command_Entry is record
      Used     : Boolean := False;
      Name     : Name_String := (others => ' ');
      Name_Len : Natural := 0;
      Help     : Help_String := (others => ' ');
      Help_Len : Natural := 0;
      Action   : Action_Procedure := null;
   end record;

   type Command_Table is array (1 .. Max_Registered_Commands) of Command_Entry;

   protected Registry is
      procedure Add
        (Name    : String;
         Help    : String;
         Action  : Action_Procedure;
         Success : out Boolean);
      function Count return Natural;
      function Find (Name : String) return Action_Procedure;
      procedure Copy
        (Index    : Positive;
         Name     : out Name_String;
         Name_Len : out Natural;
         Help     : out Help_String;
         Help_Len : out Natural);
   private
      Table : Command_Table;
      Used  : Natural := 0;
   end Registry;

   protected body Registry is
      procedure Add
        (Name    : String;
         Help    : String;
         Action  : Action_Procedure;
         Success : out Boolean)
      is
      begin
         Success := False;
         if Used = Max_Registered_Commands then
            return;
         end if;
         for I in 1 .. Used loop
            if Table (I).Name (1 .. Table (I).Name_Len) = Name then
               return;
            end if;
         end loop;
         Used := Used + 1;
         Table (Used).Used := True;
         Table (Used).Name_Len := Name'Length;
         Table (Used).Name := (others => ' ');
         Table (Used).Name (1 .. Name'Length) := Name;
         Table (Used).Help_Len := Help'Length;
         Table (Used).Help := (others => ' ');
         if Help'Length > 0 then
            Table (Used).Help (1 .. Help'Length) := Help;
         end if;
         Table (Used).Action := Action;
         Success := True;
      end Add;

      function Count return Natural is
      begin
         return Used;
      end Count;

      function Find (Name : String) return Action_Procedure is
      begin
         for I in 1 .. Used loop
            if Table (I).Name (1 .. Table (I).Name_Len) = Name then
               return Table (I).Action;
            end if;
         end loop;
         return null;
      end Find;

      procedure Copy
        (Index    : Positive;
         Name     : out Name_String;
         Name_Len : out Natural;
         Help     : out Help_String;
         Help_Len : out Natural)
      is
      begin
         if Index > Used then
            Name := (others => ' ');
            Name_Len := 0;
            Help := (others => ' ');
            Help_Len := 0;
            return;
         end if;
         Name := Table (Index).Name;
         Name_Len := Table (Index).Name_Len;
         Help := Table (Index).Help;
         Help_Len := Table (Index).Help_Len;
      end Copy;
   end Registry;

   function Register
     (Name   : String;
      Help   : String;
      Action : Action_Procedure) return Boolean
   is
      Success : Boolean := False;
   begin
      if Action = null
        or else Name'Length = 0
        or else Name'Length > Max_Command_Name
        or else Help'Length > Max_Command_Help
        or else Has_Space (Name)
        or else Is_Builtin (Name)
      then
         return False;
      end if;
      Registry.Add (Name, Help, Action, Success);
      return Success;
   end Register;
   -----------------------------------------
   procedure Help (name : String; full : String) is
   begin
      Put (name);
      Put (tab);
      Put_Line (full);
   end Help;

   procedure Help is
   begin
      Help ("help", "Display this help message");
      Help ("version", "Display version information");
      Help ("random", "Display a random number");
      Help
        ("date",
         "Display the date or set it with args: yy mm dd dayname. use . to indicate same");
      Help
        ("time",
         "Display the time or set it with args: hh mm ss. use . to indicate same");
      Help ("led", "[blue|green|red|orange|ext] toggles the led");
      Help ("crc", "hex string or quoted string to compute and display CRC");
      Help ("i2c enum", "List the devices that answer on the I2C network");
      Help ("memuse", "List memory segments of the running image");
      Help ("memcrc", "[segment] [count] CRC and timing of memory segments");
      declare
         Name     : Name_String;
         Name_Len : Natural;
         Text     : Help_String;
         Text_Len : Natural;
      begin
         for I in 1 .. Registry.Count loop
            Registry.Copy (I, Name, Name_Len, Text, Text_Len);
            Help (Name (1 .. Name_Len), Text (1 .. Text_Len));
         end loop;
      end;
   end Help;

   procedure Version is
   begin
      New_Line;
      Put ("Version ");
      Put (version_string);
      Put (bd);
      New_Line;
   end Version;

   procedure Random is
   begin
      New_Line;
      Put ("Next : ");
      Put_Line (toolkit.rng.Random'Image);
   end Random;

   procedure led (cmdline : String; work : in out SplitterType) is
      strfrom, strto : Integer := cmdline'last + 1;
   begin
      Split (cmdline, work, strfrom, strto);
      New_Line;
      Put_Line ("Not implemented");
      New_Line;
   end led;

   procedure date (cmdline : String; work : in out SplitterType) is
      use HAL;
      strfrom, strto : Integer := cmdline'last + 1;
      yy, mm, dd, wd : hal.UInt8;
   begin
      Split (cmdline, work, strfrom, strto);
      if strfrom > cmdline'last then
         New_Line;
         Put (toolkit.rtclsi.Get_Date);
         Put (" ");
         Put (toolkit.rtclsi.Get_Time);
         Put (" ");
         Put_Line (toolkit.rtclsi.TodayName);
         return;
      end if;
      New_Line;
      toolkit.rtclsi.Get_Date (yy, mm, dd, wd);
      if cmdline (strfrom .. strto) /= "." then
         yy := UInt8'Value (cmdline (strfrom .. strto));
      end if;
      Split (cmdline, work, strfrom, strto);
      if strfrom <= cmdline'last then
         if cmdline (strfrom .. strto) /= "." then
            mm := UInt8'Value (cmdline (strfrom .. strto));
         end if;
         Split (cmdline, work, strfrom, strto);
         if strfrom <= cmdline'last then
            if cmdline (strfrom .. strto) /= "." then
               dd := UInt8'Value (cmdline (strfrom .. strto));
            end if;
            Split (cmdline, work, strfrom, strto);
            if strfrom <= cmdline'last then
               if cmdline (strfrom .. strto) /= "." then
                  wd := UInt8'Value (cmdline (strfrom .. strto));
               end if;
            end if;
         end if;
      end if;
      toolkit.rtclsi.Set_Date
        (Year => yy, Month => mm, Day => dd, Weekday => wd);
   end date;

   procedure time (cmdline : String; work : in out SplitterType) is
      use HAL;
      strfrom, strto : Integer := cmdline'last + 1;
      hh, mm, ss     : hal.UInt8;
   begin

      Split (cmdline, work, strfrom, strto);
      if strfrom > cmdline'last then
         New_Line;
         Put (toolkit.rtclsi.Get_Time);
         Put (" ");
         Put_Line (toolkit.rtclsi.TodayName);
         return;
      end if;
      New_Line;
      toolkit.rtclsi.Get_Time (hh, mm, ss);
      if cmdline (strfrom .. strto) /= "." then
         hh := UInt8'Value (cmdline (strfrom .. strto));
      end if;
      Split (cmdline, work, strfrom, strto);
      if strfrom <= cmdline'last then
         if cmdline (strfrom .. strto) /= "." then
            mm := UInt8'Value (cmdline (strfrom .. strto));
         end if;
         Split (cmdline, work, strfrom, strto);
         if strfrom <= cmdline'last then
            if cmdline (strfrom .. strto) /= "." then
               ss := UInt8'Value (cmdline (strfrom .. strto));
            end if;
         end if;
      end if;
      toolkit.rtclsi.Set_Time (Hour => hh, Minute => mm, Second => ss);
   end time;

   procedure crc (cmdline : String; work : in out SplitterType) is
      use toolkit.crc;
      use System.Storage_Elements;
      use type System.Storage_Elements.Storage_Offset;
      testvector  : aliased constant Block_32 (1 .. 2) :=
        (1 => 16#1234_5678#, 2 => 16#dead_beef#);
      testvector2 : aliased constant Block_32 :=
        (1 => 16#1#, 2 => 16#2#, 3 => 16#3#, 4 => 16#4#);
      for testvector'Alignment use 4;
      for testvector2'Alignment use 4;
      result      : Interfaces.Unsigned_32;

      strfrom, strto : Integer := cmdline'last + 1;


      --  Little-Endian (right-justified) ÃÂ¢ÃÂÃÂ [0x01,0x02,0x03] ÃÂ¢ÃÂÃÂ 0x00030201
      --  Bytes   Input                        CRC
      --  1       [0x01]                       0xC3C5C0CC  ÃÂ¢ÃÂÃÂ same as word input 0x00000001
      --  2       [0x01,0x02]                  0x63375EC3
      --  3       [0x01,0x02,0x03]             0x615EAB4A
      --  4       [0x01,0x02,0x03,0x04]        0x1DABE74F
      --  5       [0x01..0x05]                 0xBA237BE3
      --  6       [0x01..0x06]                 0x5FF5C445
      --  7       [0x01..0x07]                 0x5AFE83D0
      --  8       [0x01..0x08]                 0xA3141BDA

      vector1 : aliased Block_32 (1 .. 2) :=
        (1 => 16#1234_5678#, 2 => 16#dead_beef#);
      for vector1'Alignment use 4;
      vector2 : aliased Block_32 :=
        (1 => 16#1#, 2 => 16#2#, 3 => 16#3#, 4 => 16#4#);
      for vector2'Alignment use 4;

      vector1_ptr : Block_32_Ptr :=
        new Block_32'(1 => 16#1234_5678#, 2 => 16#dead_beef#);
      vector2_ptr : Block_32_Ptr :=
        new Block_32'(1 => 16#1#, 2 => 16#2#, 3 => 16#3#, 4 => 16#4#);

      vector : aliased constant Block_8 :=
        (1 => 16#01#,
         2 => 16#02#,
         3 => 16#03#,
         4 => 16#04#,
         5 => 16#05#,
         6 => 16#06#,
         7 => 16#07#,
         8 => 16#08#);

      procedure Test_Vectors is
      begin
         result := Calculate (vector1_ptr);
         Put_Line ("CRC of " & vector1'Image & " is: " & hex.Image (result));
         result := Calculate (vector1'Address, vector1'Size / 8);
         Put_Line ("Calculated as a block is: " & hex.Image (result));

         result := Calculate (vector2_ptr);
         Put_Line ("CRC of " & vector2'Image & " is: " & hex.Image (result));
         result := Calculate (vector2'Address, vector2'Size / 8);
         Put_Line ("Calculated as a block is: " & hex.Image (result));

         for i in vector'Range loop
            result := Calculate (vector'Address, i);
            Put_Line
              ("CRC of "
               & Integer'Image (i)
               & " bytes is: "
               & hex.Image (result));
         end loop;

      end Test_Vectors;

   begin

      Split (cmdline, work, strfrom, strto);
      if strfrom < cmdline'last then
         if cmdline (strfrom) = '"' then
            result :=
              toolkit.crc.Calculate
                (cmdline (strfrom + 1)'Address, strto - strfrom);
            Put_Line (hex.Image (result));
            New_Line;
         else
            New_Line;
            declare
               valuestr : aliased String := cmdline (strfrom .. strto);
               value    :
                 aliased System.Storage_Elements.Storage_Array
                           (1 .. Storage_Offset (valuestr'length / 2)) :=
                   hex.Value (valuestr);
            begin
               result := toolkit.crc.Calculate (value'Address, value'Length);
               Put_Line (hex.Image (result));
            end;
         end if;
         return;
      end if;

      Test_Vectors;

   end crc;

   -- codemd: begin segment=cmdi2cenum caption="i2c enum : list devices on the I2C network"
   procedure i2c_enum is
      use type hal.UInt7;
      use type hal.i2c.I2C_Status;
      stat  : hal.i2c.I2C_Status;
      found : toolkit.i2c.Device_Map;
      count : Natural;
   begin
      toolkit.i2c.Enumerate (stat, found, count);
      New_Line;
      --  i2cdetect style grid. rows are the high nibble of the 7 bit address
      Put_Line ("     0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f");
      for row in hal.UInt7 range 0 .. 7 loop
         declare
            line : String (1 .. 52) := (others => ' ');
            col  : Positive := 5;
            a    : hal.UInt7;
         begin
            line (1 .. 3) := hex.Image (Interfaces.Unsigned_8 (row * 16)) & ":";
            for c in hal.UInt7 range 0 .. 15 loop
               a := row * 16 + c;
               if a < toolkit.i2c.First_Address
                 or else a > toolkit.i2c.Last_Address
               then
                  null;   --  reserved address, not probed
               elsif found (a) then
                  line (col .. col + 1) := hex.Image (Interfaces.Unsigned_8 (a));
               else
                  line (col .. col + 1) := "--";
               end if;
               col := col + 3;
            end loop;
            Put_Line (line);
         end;
      end loop;
      if stat /= hal.i2c.Ok then
         Put_Line ("Scan stopped: bus " & stat'Image);
      end if;
      Put ("Found" & count'Image & " device(s)");
      for a in toolkit.i2c.First_Address .. toolkit.i2c.Last_Address loop
         if found (a) then
            Put (" 0x" & hex.Image (Interfaces.Unsigned_8 (a)));
         end if;
      end loop;
      New_Line;
   end i2c_enum;

   procedure i2c (cmdline : String; work : in out SplitterType) is
      strfrom, strto : Integer := cmdline'last + 1;
   begin
      Split (cmdline, work, strfrom, strto);
      if strfrom <= cmdline'last and then cmdline (strfrom .. strto) = "enum"
      then
         i2c_enum;
      else
         New_Line;
         Put_Line ("Usage: i2c enum");
      end if;
   end i2c;
   -- codemd: end

   --  Formatting helpers for memuse and memcrc.

   function Trim (Text : String) return String is
     (if Text'Length > 0 and then Text (Text'First) = ' '
      then Text (Text'First + 1 .. Text'Last)
      else Text);

   function Pad_Right (Text : String; Width : Natural) return String is
      Result : String (1 .. Width) := (others => ' ');
   begin
      if Text'Length <= Width then
         Result (1 .. Text'Length) := Text;
      else
         --  Never cut off part of a name or a number.
         return Text & " ";
      end if;
      return Result;
   end Pad_Right;

   function Pad_Left (Text : String; Width : Natural) return String is
      Result : String (1 .. Width) := (others => ' ');
   begin
      if Text'Length <= Width then
         Result (Width - Text'Length + 1 .. Width) := Text;
      else
         --  Never cut off part of a number.
         return Text;
      end if;
      return Result;
   end Pad_Left;

   function Hex32 (Value : Interfaces.Unsigned_32) return String is
     ("0x" & hex.Image (Value));

   function Commas (Value : Interfaces.Unsigned_64) return String is
      Raw    : constant String := Trim (Value'Image);
      Groups : constant Natural := (Raw'Length - 1) / 3;
      Result : String (1 .. Raw'Length + Groups);
      Src    : Natural := Raw'Last;
      Dst    : Natural := Result'Last;
      Count  : Natural := 0;
   begin
      while Src >= Raw'First loop
         Result (Dst) := Raw (Src);
         Count := Count + 1;
         if Count mod 3 = 0 and then Src > Raw'First then
            Dst := Dst - 1;
            Result (Dst) := ',';
         end if;
         Dst := Dst - 1;
         Src := Src - 1;
      end loop;
      return Result;
   end Commas;

   function Is_Number (Text : String) return Boolean is
   begin
      if Text'Length = 0 then
         return False;
      end if;
      for C of Text loop
         if C not in '0' .. '9' then
            return False;
         end if;
      end loop;
      return True;
   end Is_Number;

   -- codemd: begin segment=cmdmemuse caption="memuse : list memory segments of the running image"
   procedure Memuse is
      use toolkit.memmap;
      use type Interfaces.Unsigned_32;
      use type Interfaces.Unsigned_64;
      Table : constant Segment_Table := Layout;
      U     : constant Usage := Memory_Usage;

      procedure Row (Item : Segment) is
      begin
         Put (Pad_Right (Item.Name (1 .. Max_Name), Max_Name + 1));
         Put (Hex32 (Item.Start));
         Put ("  ");
         if Item.Size = 0 then
            Put (Pad_Left ("-", 10));
         else
            Put (Hex32 (Last_Byte (Item)));
         end if;
         Put ("  ");
         Put (Pad_Left (Commas (Interfaces.Unsigned_64 (Item.Size)), 10));
         if Item.Has_Load then
            Put ("   load " & Hex32 (Item.Load));
         end if;
         New_Line;
      end Row;

      function Percent
        (Used, Limit : Interfaces.Unsigned_32) return String
      is
        (Trim (Interfaces.Unsigned_32'Image
                 (Interfaces.Unsigned_32
                    ((Interfaces.Unsigned_64 (Used) * 100)
                     / Interfaces.Unsigned_64 (Limit)))));
   begin
      New_Line;
      Put_Line ("Segment          Start       End               Size");
      for I in 1 .. Table.Count loop
         Row (Table.Items (I));
      end loop;
      Put_Line
        ("Flash used "
         & Commas (Interfaces.Unsigned_64 (U.Flash_Used))
         & " of "
         & Commas (Interfaces.Unsigned_64 (U.Flash_Limit))
         & " (" & Percent (U.Flash_Used, U.Flash_Limit) & "%)   RAM used "
         & Commas (Interfaces.Unsigned_64 (U.Ram_Used))
         & " of "
         & Commas (Interfaces.Unsigned_64 (U.Ram_Limit))
         & " (" & Percent (U.Ram_Used, U.Ram_Limit) & "%)");
      Put_Line ("CCM used "
                & Commas (Interfaces.Unsigned_64 (U.Ccm_Used))
                & " of "
                & Commas (Interfaces.Unsigned_64 (U.Ccm_Limit)));
      Put_Line ("Task stacks are included in .bss.");
   end Memuse;
   -- codemd: end

   -- codemd: begin segment=cmdmemcrc caption="memcrc : CRC and timing of each memory segment"
   --  memcrc uses toolkit.crc, the STM32 hardware CRC unit (CRC-32,
   --  polynomial 0x04C11DB7, initial value 0xFFFFFFFF, no reflection, no
   --  final XOR, little-endian words, zero-padded tail). That unit is shared
   --  with the crc command and toolkit.novram. memcrc does not lock it, so
   --  its results are only valid while no other task uses toolkit.crc.
   --  Compare flash rows on the host with the devops CRC tool.
   procedure Memcrc (cmdline : String; work : in out SplitterType) is
      use type Interfaces.Unsigned_32;
      use type Interfaces.Unsigned_64;
      use type Ada.Real_Time.Time;
      package Memmap renames toolkit.memmap;

      Table : constant Memmap.Segment_Table := Memmap.Crc_Layout;

      From, To  : Integer;
      Name      : String (1 .. 16) := (others => ' ');
      Name_Len  : Natural := 0;
      Count     : Positive := 1;
      Have_Name : Boolean := False;
      Have_Cnt  : Boolean := False;
      Selected  : Natural := 0;  --  0 means all rows
      Use_Code  : Boolean := False;

      Total_Size : Interfaces.Unsigned_64 := 0;
      Total_Us   : Interfaces.Unsigned_64 := 0;

      procedure Usage_Error (Reason : String) is
      begin
         Put_Line (Reason);
         Put_Line ("Usage: memcrc [segment] [count 1..100]");
         Put ("Segments: code");
         for I in 1 .. Table.Count loop
            Put (" " & Memmap.Key (Table.Items (I).Id));
         end loop;
         New_Line;
      end Usage_Error;

      function Elapsed_Us
        (First, Last : Ada.Real_Time.Time) return Interfaces.Unsigned_64
      is
         Seconds : constant Duration :=
           Ada.Real_Time.To_Duration (Last - First);
      begin
         if Seconds <= 0.0 then
            return 0;
         end if;
         return Interfaces.Unsigned_64 (Seconds * 1_000_000.0 + 0.5);
      end Elapsed_Us;

      procedure Crc_Row (Item : Memmap.Segment) is
         Addr      : constant System.Address :=
           System.Storage_Elements.To_Address
             (System.Storage_Elements.Integer_Address (Item.Start));
         First_Crc : Interfaces.Unsigned_32 := 0;
         Crc       : Interfaces.Unsigned_32;
         Changed   : Boolean := False;
         Sum_Us    : Interfaces.Unsigned_64 := 0;
         T0, T1    : Ada.Real_Time.Time;
         Average   : Interfaces.Unsigned_64;
      begin
         Put (Pad_Right (Item.Name (1 .. Memmap.Max_Name),
                        Memmap.Max_Name + 1));
         Put (Hex32 (Item.Start));
         Put ("  ");
         Put (Pad_Left (Commas (Interfaces.Unsigned_64 (Item.Size)), 10));
         Put ("  ");
         Total_Size := Total_Size + Interfaces.Unsigned_64 (Item.Size);
         if Item.Size = 0 then
            --  Empty segments are skipped.
            Put_Line (Pad_Left ("-", 10) & "  " & Pad_Left ("-", 10)
                      & "  " & Pad_Left ("-", 9));
            return;
         end if;

         for N in 1 .. Count loop
            T0 := Ada.Real_Time.Clock;
            Crc := toolkit.crc.Calculate (Addr, Positive (Item.Size));
            T1 := Ada.Real_Time.Clock;
            if N = 1 then
               First_Crc := Crc;
            elsif Crc /= First_Crc then
               Changed := True;
            end if;
            Sum_Us := Sum_Us + Elapsed_Us (T0, T1);
         end loop;

         Average := (Sum_Us + Interfaces.Unsigned_64 (Count) / 2)
           / Interfaces.Unsigned_64 (Count);
         Total_Us := Total_Us + Average;
         Put (Hex32 (First_Crc));
         Put ("  ");
         Put (Pad_Left (Commas (Average), 10));
         Put ("  ");
         if Average = 0 then
            Put (Pad_Left ("-", 9));
         else
            Put (Pad_Left
                   (Commas ((Interfaces.Unsigned_64 (Item.Size) * 1000)
                            / Average),
                    9));
         end if;
         if Changed then
            Put ("  changed");
         end if;
         New_Line;
      end Crc_Row;
   begin
      Split (cmdline, work, From, To);
      while To >= From loop
         declare
            Token : constant String := cmdline (From .. To);
         begin
            if Is_Number (Token) then
               if Have_Cnt or else Token'Length > 3 then
                  Usage_Error ("Count must be 1..100, given once");
                  return;
               end if;
               declare
                  N : constant Integer := Integer'Value (Token);
               begin
                  if N < 1 or else N > 100 then
                     Usage_Error ("Count must be 1..100");
                     return;
                  end if;
                  Count := N;
                  Have_Cnt := True;
               end;
            elsif not Have_Name and then not Have_Cnt
              and then Token'Length <= Name'Length
            then
               Name_Len := Token'Length;
               Name (1 .. Name_Len) := Token;
               Have_Name := True;
            else
               Usage_Error ("Unexpected argument: " & Token);
               return;
            end if;
         end;
         Split (cmdline, work, From, To);
      end loop;

      if Have_Name then
         if Name (1 .. Name_Len) = "code" then
            Use_Code := True;
         elsif Memmap.Find (Table, Name (1 .. Name_Len), Selected) then
            null;
         else
            Usage_Error ("No segment named " & Name (1 .. Name_Len));
            return;
         end if;
      end if;

      New_Line;
      Put_Line ("CRC: STM32 CRC-32 (0x04C11DB7), N=" & Trim (Count'Image));
      Put_Line
        ("Segment          Start       "
         & "      Size  CRC          Time (us)   Bytes/ms");

      if Use_Code then
         Crc_Row (Memmap.Code_Range);
      else
         for I in 1 .. Table.Count loop
            if Selected = 0 or else Selected = I then
               Crc_Row (Table.Items (I));
            end if;
         end loop;
      end if;

      if Selected = 0 and then not Use_Code then
         Put (Pad_Right ("Total", Memmap.Max_Name + 1));
         Put (Pad_Right ("-", 10));
         Put ("  ");
         Put (Pad_Left (Commas (Total_Size), 10));
         Put ("  ");
         Put (Pad_Left ("-", 10));
         Put ("  ");
         Put (Pad_Left (Commas (Total_Us), 10));
         Put ("  ");
         if Total_Us = 0 then
            Put (Pad_Left ("-", 9));
         else
            Put (Pad_Left (Commas ((Total_Size * 1000) / Total_Us), 9));
         end if;
         New_Line;
      end if;
      Put_Line ("Flash CRCs are stable; RAM CRCs are snapshots."
                & " Times are approximate.");
   end Memcrc;
   -- codemd: end

   -----------------------------------------
   procedure Execute (Req : String) is
      from, to : Integer;
      splitter : SplitterType := (length => Req'Length, ptr => Req'First);
   begin
      Split (Req, splitter, from, to);
      if to < from then
         Put_Line ("No command entered");
         Help;
         return;
      end if;

      if Req (from .. to) = "help" then
         Help;
      elsif Req (from .. to) = "version" then
         Version;
      elsif Req (from .. to) = "random" then
         Random;
      elsif Req (from .. to) = "date" then
         Date (Req, splitter);
      elsif Req (from .. to) = "time" then
         Time (Req, splitter);
      elsif Req (from .. to) = "led" then
         LED (Req, splitter);
      elsif Req (from .. to) = "crc" then
         CRC (Req, splitter);
      elsif Req (from .. to) = "i2c" then
         I2C (Req, splitter);
      elsif Req (from .. to) = "memuse" then
         Memuse;
      elsif Req (from .. to) = "memcrc" then
         Memcrc (Req, splitter);
      else
         declare
            Action : constant Action_Procedure :=
              Registry.Find (Req (from .. to));
         begin
            if Action /= null then
               Action (Req);
            else
               Put_Line ("Unknown command: " & Req);
               Help;
            end if;
         end;
      end if;
   end Execute;

end toolkit.cli.cmd;
