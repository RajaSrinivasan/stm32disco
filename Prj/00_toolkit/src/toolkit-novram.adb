with System.Storage_Elements; use System.Storage_Elements;

with HAL;
with toolkit.crc;
with toolkit.logs;
with toolkit.rtclsi;
with toolkit.flash;

package body toolkit.novram is
   pragma SPARK_Mode (Off);
   use type toolkit.flash.Status;
   use type Unsigned_16;

   myname : constant toolkit.logs.Source_Name_Type := "novram";

   function Byte_At (Address : Unsigned_32) return Unsigned_8 is
     (toolkit.flash.Byte_At (Address));

   function In_Window (Address, Length : Unsigned_32) return Boolean is
     (Length > 0
      and then Address >= Novram_Start
      and then Address < Novram_End
      and then Length <= Novram_End - Address);

   procedure Erase_Bank
     (Bank_Start : Unsigned_32;
      Outcome    : out toolkit.flash.Status)
   is
      Index : Unsigned_32;
   begin
      if Bank_Start = Bank_A_Start then
         Index := 10;
      elsif Bank_Start = Bank_B_Start then
         Index := 11;
      else
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      toolkit.flash.Erase_Sector (Index, Outcome);
   end Erase_Bank;

   procedure Program_Window
     (Address : Unsigned_32;
      Data    : Storage_Array;
      Outcome : out toolkit.flash.Status)
   is
   begin
      if Data'Length > 0
        and then not In_Window (Address, Unsigned_32 (Data'Length))
      then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      toolkit.flash.Program (Address, Data, Outcome);
   end Program_Window;

   procedure Corrupt_Byte
     (Address : Unsigned_32;
      Outcome : out toolkit.flash.Status)
   is
      Current : Unsigned_8;
      Target  : Unsigned_8;
      Aligned : Unsigned_32;
      Half    : Unsigned_16;
   begin
      Outcome := toolkit.flash.OK;
      if not In_Window (Address, 1) then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      Current := toolkit.flash.Byte_At (Address);
      if Current = 0 then
         Outcome := toolkit.flash.Failed;
         return;
      end if;
      Target := Current and (Current - 1);
      toolkit.flash.Begin_Program (Outcome);
      if Outcome /= toolkit.flash.OK then
         return;
      end if;
      Aligned := Address and not 1;
      if Address = Aligned then
         Half := Unsigned_16 (Target)
           or Shift_Left
             (Unsigned_16 (toolkit.flash.Byte_At (Address + 1)), 8);
      else
         Half := Unsigned_16 (toolkit.flash.Byte_At (Aligned))
           or Shift_Left (Unsigned_16 (Target), 8);
      end if;
      toolkit.flash.Program_Halfword (Aligned, Half, Outcome);
      toolkit.flash.End_Program;
   end Corrupt_Byte;

   Header_Size : constant := 64;
   --  16 key + 2 lengths + 2 pad + payload + 4 CRC.
   Record_Size : constant := 16 + 2 + 2 + Max_Payload + 4;

   Magic_0 : constant Unsigned_8 := Character'Pos ('N');
   Magic_1 : constant Unsigned_8 := Character'Pos ('V');
   Magic_2 : constant Unsigned_8 := Character'Pos ('R');
   Magic_3 : constant Unsigned_8 := Character'Pos ('M');

   Off_Version     : constant Storage_Offset := 4;
   Off_Flags       : constant Storage_Offset := 6;
   Off_Name        : constant Storage_Offset := 8;
   Off_Created     : constant Storage_Offset := 24;
   Off_Sequence    : constant Storage_Offset := 32;
   Off_Available   : constant Storage_Offset := 36;
   Off_Occupied    : constant Storage_Offset := 38;
   Off_Contents    : constant Storage_Offset := 40;
   Off_Header_CRC  : constant Storage_Offset := 44;
   Off_Last_Commit : constant Storage_Offset := 48;

   Slots : array (1 .. Max_Slots) of Slot_Record;
   Defaults : array (1 .. Max_Slots) of Storage_Array (1 .. Max_Payload) :=
     (others => (others => 0));
   Shadows : array (1 .. Max_Slots) of Storage_Array (1 .. Max_Payload) :=
     (others => (others => 0));

   Images : array (1 .. Max_Slots) of Slot_Image_Fn := (others => null);
   Parses : array (1 .. Max_Slots) of Slot_Parse_Fn := (others => null);

   Count         : Natural := 0;
   Ready         : Boolean := False;
   Empty_Boot    : Boolean := False;
   Wiped_Boot    : Boolean := False;
   Mismatch_Boot : Boolean := False;
   Created_Known : Boolean := False;
   Active        : Unsigned_32 := 0;
   Seq           : Unsigned_32 := 0;
   Contents      : Unsigned_32 := 0;
   Db_Name       : Key_String := (Length => 5, Text => "disco           ");
   Stored_Db     : Key_String;
   Stored_Ver    : Unsigned_16 := 0;
   Stored_Fl     : Unsigned_16 := 0;
   Mismatch_At   : Unsigned_32 := 0;
   Created_At    : Stamp;
   Commit_At     : Stamp;
   Shown         : Database_Info;

   Scratch : Storage_Array (1 .. Record_Size);
   Header  : Storage_Array (1 .. Header_Size);
   Image   : Storage_Array (1 .. Max_Slots * Record_Size);

   function To_Flash_Status (S : toolkit.flash.Status) return Flash_Status is
   begin
      case S is
         when toolkit.flash.OK       => return OK;
         when toolkit.flash.Failed   => return Failed;
         when toolkit.flash.Rejected => return Rejected;
         when toolkit.flash.Timeout  => return Timeout;
      end case;
   end To_Flash_Status;

   function Initialized return Boolean is (Ready);
   function Mismatched return Boolean is (Mismatch_Boot);
   function Active_Bank return Unsigned_32 is (Active);
   function Sequence return Unsigned_32 is (Seq);
   function First_Boot return Boolean is (Empty_Boot);
   function Registered_Count return Natural is (Count);
   function Info return Database_Info is (Shown);

   function Status_Of (Slot : Slot_Id) return Slot_Status is
   begin
      if Slot = 0 then
         return Uninitialized;
      end if;
      return Slots (Integer (Slot)).Status;
   end Status_Of;

   function Kind_Of (Slot : Slot_Id) return Value_Kind is
   begin
      if Slot = 0 then
         return Kind_Raw;
      end if;
      return Slots (Integer (Slot)).Kind;
   end Kind_Of;

   function Key_Of (Slot : Slot_Id) return String is
   begin
      if Slot = 0 then
         return "";
      end if;
      return Slots (Integer (Slot)).Key.Text
        (1 .. Slots (Integer (Slot)).Key.Length);
   end Key_Of;

   function CRC_Of (Slot : Slot_Id) return Unsigned_32 is
   begin
      if Slot = 0 then
         return 0;
      end if;
      return Slots (Integer (Slot)).CRC;
   end CRC_Of;

   function Payload_Length (Slot : Slot_Id) return Natural is
   begin
      if Slot = 0 then
         return 0;
      end if;
      return Slots (Integer (Slot)).Length;
   end Payload_Length;

   procedure Publish_Info is
   begin
      Shown :=
        (Name            => Db_Name.Text,
         Name_Length     => Db_Name.Length,
         Version         => Design_Version,
         Flags           => 0,
         Slots_Available => Max_Slots,
         Slots_Occupied  => Count,
         Sequence        => Seq,
         Contents_CRC    => Contents,
         Created         => Created_At,
         Last_Commit     => Commit_At,
         First_Boot      => Empty_Boot,
         Wiped           => Wiped_Boot,
         Mismatch        => Mismatch_Boot,
         Mismatch_Bank   => Mismatch_At,
         Stored_Name     => Stored_Db.Text,
         Stored_Name_Length => Stored_Db.Length,
         Stored_Version  => Stored_Ver,
         Stored_Flags    => Stored_Fl);
   end Publish_Info;

   procedure Copy_Bytes
     (From : System.Address;
      To   : out Storage_Array)
   is
      Src : Storage_Array (1 .. To'Length);
      for Src'Address use From;
   begin
      To := Src;
   end Copy_Bytes;

   procedure Store_Bytes
     (From : Storage_Array;
      To   : System.Address)
   is
      Dest : Storage_Array (1 .. From'Length);
      for Dest'Address use To;
   begin
      Dest := From;
   end Store_Bytes;

   function Key_Match (Slot : Slot_Record; Key : String) return Boolean is
   begin
      return Slot.Used
        and then Slot.Key.Length = Key'Length
        and then Slot.Key.Text (1 .. Key'Length) = Key;
   end Key_Match;

   function Find (Key : String) return Slot_Id is
   begin
      for I in 1 .. Count loop
         if Key_Match (Slots (I), Key) then
            return Slot_Id (I);
         end if;
      end loop;
      return 0;
   end Find;

   procedure Register
     (Key          : String;
      Kind         : Value_Kind;
      Default_Addr : System.Address;
      Length       : Natural;
      Slot         : out Slot_Id)
   is
   begin
      Slot := 0;
      if Mismatch_Boot then
         toolkit.logs.logger.Put_Line
           ("register refused: NOVRAM mismatch; banks left intact",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      if Length = 0 or else Length > Max_Payload
        or else Key'Length = 0 or else Key'Length > Max_Key
        or else Count = Max_Slots
      then
         toolkit.logs.logger.Put_Line
           ("register rejected for key length/payload",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      if Find (Key) /= 0 then
         toolkit.logs.logger.Put_Line
           ("duplicate key " & Key, level => toolkit.logs.ERROR,
            source => myname);
         return;
      end if;

      Count := Count + 1;
      Slots (Count).Used := True;
      Slots (Count).Key.Length := Key'Length;
      Slots (Count).Key.Text (1 .. Key'Length) := Key;
      Slots (Count).Kind := Kind;
      Slots (Count).Length := Length;
      Slots (Count).Status := Uninitialized;
      Defaults (Count) := (others => 0);
      Shadows (Count) := (others => 0);
      declare
         Bytes : Storage_Array (1 .. Storage_Offset (Length));
      begin
         Copy_Bytes (Default_Addr, Bytes);
         Defaults (Count) (1 .. Bytes'Length) := Bytes;
         Shadows (Count) (1 .. Bytes'Length) := Bytes;
      end;
      Slot := Slot_Id (Count);
      Images (Count) := null;
      Parses (Count) := null;
   end Register;

   procedure Set_Text_Codec
     (Slot  : Slot_Id;
      Image : Slot_Image_Fn;
      Parse : Slot_Parse_Fn)
   is
   begin
      if Slot = 0 then
         return;
      end if;
      Images (Integer (Slot)) := Image;
      Parses (Integer (Slot)) := Parse;
   end Set_Text_Codec;

   function Image_Fn (Slot : Slot_Id) return Slot_Image_Fn is
   begin
      if Slot = 0 then
         return null;
      end if;
      return Images (Integer (Slot));
   end Image_Fn;

   function Parse_Fn (Slot : Slot_Id) return Slot_Parse_Fn is
   begin
      if Slot = 0 then
         return null;
      end if;
      return Parses (Integer (Slot));
   end Parse_Fn;

   function U16_At (Buf : Storage_Array; Offset : Storage_Offset)
     return Unsigned_16
   is
     (Unsigned_16 (Buf (Buf'First + Offset))
      or Shift_Left (Unsigned_16 (Buf (Buf'First + Offset + 1)), 8));

   function U32_At (Buf : Storage_Array; Offset : Storage_Offset)
     return Unsigned_32
   is
     (Unsigned_32 (Buf (Buf'First + Offset))
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 1)), 8)
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 2)), 16)
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 3)), 24));

   procedure Put_U16
     (Buf    : in out Storage_Array;
      Offset : Storage_Offset;
      Value  : Unsigned_16)
   is
   begin
      Buf (Buf'First + Offset) := Storage_Element (Value and 16#FF#);
      Buf (Buf'First + Offset + 1) :=
        Storage_Element (Shift_Right (Value, 8) and 16#FF#);
   end Put_U16;

   procedure Put_U32
     (Buf    : in out Storage_Array;
      Offset : Storage_Offset;
      Value  : Unsigned_32)
   is
   begin
      Buf (Buf'First + Offset)     := Storage_Element (Value and 16#FF#);
      Buf (Buf'First + Offset + 1) :=
        Storage_Element (Shift_Right (Value, 8) and 16#FF#);
      Buf (Buf'First + Offset + 2) :=
        Storage_Element (Shift_Right (Value, 16) and 16#FF#);
      Buf (Buf'First + Offset + 3) :=
        Storage_Element (Shift_Right (Value, 24) and 16#FF#);
   end Put_U32;

   function CRC_Of_Bytes (Data : Storage_Array) return Unsigned_32 is
   begin
      if Data'Length = 0 then
         return toolkit.crc.Calculate (Unsigned_32'(0));
      end if;
      return toolkit.crc.Calculate (Data'Address, Data'Length);
   end CRC_Of_Bytes;

   function Now return Stamp is
      Y, M, D, WD, H, Min, Sec : HAL.UInt8;
   begin
      toolkit.rtclsi.Get_Date (Y, M, D, WD);
      toolkit.rtclsi.Get_Time (H, Min, Sec);
      return
        (Year => Unsigned_8 (Y), Month => Unsigned_8 (M), Day => Unsigned_8 (D),
         Hour => Unsigned_8 (H), Minute => Unsigned_8 (Min),
         Second => Unsigned_8 (Sec), Weekday => Unsigned_8 (WD));
   end Now;

   procedure Put_Stamp
     (Buf    : in out Storage_Array;
      Offset : Storage_Offset;
      Value  : Stamp)
   is
   begin
      Buf (Buf'First + Offset)     := Storage_Element (Value.Year);
      Buf (Buf'First + Offset + 1) := Storage_Element (Value.Month);
      Buf (Buf'First + Offset + 2) := Storage_Element (Value.Day);
      Buf (Buf'First + Offset + 3) := Storage_Element (Value.Hour);
      Buf (Buf'First + Offset + 4) := Storage_Element (Value.Minute);
      Buf (Buf'First + Offset + 5) := Storage_Element (Value.Second);
      Buf (Buf'First + Offset + 6) := Storage_Element (Value.Weekday);
   end Put_Stamp;

   function Get_Stamp (Buf : Storage_Array; Offset : Storage_Offset)
     return Stamp
   is
     (Year    => Unsigned_8 (Buf (Buf'First + Offset)),
      Month   => Unsigned_8 (Buf (Buf'First + Offset + 1)),
      Day     => Unsigned_8 (Buf (Buf'First + Offset + 2)),
      Hour    => Unsigned_8 (Buf (Buf'First + Offset + 3)),
      Minute  => Unsigned_8 (Buf (Buf'First + Offset + 4)),
      Second  => Unsigned_8 (Buf (Buf'First + Offset + 5)),
      Weekday => Unsigned_8 (Buf (Buf'First + Offset + 6)));

   function Header_CRC_Input (Buf : Storage_Array) return Storage_Array is
      --  Everything except the CRC word at offset 44.
      Outb : Storage_Array (1 .. 60);
   begin
      Outb (1 .. 44) := Buf (Buf'First .. Buf'First + 43);
      Outb (45 .. 60) := Buf (Buf'First + 48 .. Buf'First + 63);
      return Outb;
   end Header_CRC_Input;

   function Magic_OK (Buf : Storage_Array) return Boolean is
     (Unsigned_8 (Buf (Buf'First)) = Magic_0
      and then Unsigned_8 (Buf (Buf'First + 1)) = Magic_1
      and then Unsigned_8 (Buf (Buf'First + 2)) = Magic_2
      and then Unsigned_8 (Buf (Buf'First + 3)) = Magic_3);

   function Structural_OK (Bank : Unsigned_32) return Boolean is
      Stored : Unsigned_32;
      Input  : Storage_Array (1 .. 60);
   begin
      toolkit.flash.Read (Bank, Header);
      if not Magic_OK (Header) then
         return False;
      end if;
      Input := Header_CRC_Input (Header);
      Stored := U32_At (Header, Off_Header_CRC);
      return Stored = CRC_Of_Bytes (Input);
   end Structural_OK;

   function Stored_Name return String is
      Last : Natural := 0;
      Text : String (1 .. Max_Key);
   begin
      for I in 0 .. Max_Key - 1 loop
         exit when Header (Header'First + Off_Name + Storage_Offset (I)) = 0;
         Last := I + 1;
         Text (Last) :=
           Character'Val (Header (Header'First + Off_Name + Storage_Offset (I)));
      end loop;
      return Text (1 .. Last);
   end Stored_Name;

   function Compatible return Boolean is
      Version : constant Unsigned_16 := U16_At (Header, Off_Version);
      Flags   : constant Unsigned_16 := U16_At (Header, Off_Flags);
      Stored  : constant String := Stored_Name;
   begin
      return Version = Design_Version
        and then Flags = 0
        and then Stored = Db_Name.Text (1 .. Db_Name.Length);
   end Compatible;

   function Record_Address (Bank : Unsigned_32; Index : Natural)
     return Unsigned_32
   is
     (Bank + Unsigned_32 (Header_Size + Index * Record_Size));

   function Record_Key (Buf : Storage_Array) return String is
      Key_Len : constant Natural := Natural (Buf (Buf'First + 16));
      Text    : String (1 .. Max_Key);
   begin
      if Key_Len = 0 or else Key_Len > Max_Key then
         return "";
      end if;
      for I in 1 .. Key_Len loop
         Text (I) := Character'Val (Buf (Buf'First + Storage_Offset (I - 1)));
      end loop;
      return Text (1 .. Key_Len);
   end Record_Key;

   function Record_CRC_Valid (Buf : Storage_Array) return Boolean is
      Key_Len : constant Natural := Natural (Buf (Buf'First + 16));
      Pay_Len : constant Natural := Natural (Buf (Buf'First + 17));
      Stored  : Unsigned_32;
      CRC_Buf : Storage_Array (1 .. 16 + 2 + Max_Payload);
      N       : Storage_Offset := 0;
   begin
      if Key_Len = 0 or else Key_Len > Max_Key
        or else Pay_Len = 0 or else Pay_Len > Max_Payload
      then
         return False;
      end if;
      for I in 0 .. 15 loop
         N := N + 1;
         CRC_Buf (N) := Buf (Buf'First + Storage_Offset (I));
      end loop;
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 16);
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 17);
      for I in 0 .. Pay_Len - 1 loop
         N := N + 1;
         CRC_Buf (N) := Buf (Buf'First + 20 + Storage_Offset (I));
      end loop;
      Stored := U32_At (Buf, 20 + Max_Payload);
      return Stored = CRC_Of_Bytes (CRC_Buf (1 .. N));
   end Record_CRC_Valid;

   procedure Load_Default (Index : Positive) is
   begin
      Shadows (Index) := Defaults (Index);
      Slots (Index).Status := Defaulted;
   end Load_Default;

   procedure Apply_Record (Buf : Storage_Array; Outcome : out Slot_Status) is
      Key     : constant String := Record_Key (Buf);
      Id      : constant Slot_Id := Find (Key);
      Pay_Len : Natural;
   begin
      Outcome := Defaulted;
      if Id = 0 then
         return;
      end if;
      Pay_Len := Natural (Buf (Buf'First + 17));
      if not Record_CRC_Valid (Buf)
        or else Pay_Len /= Slots (Integer (Id)).Length
      then
         Load_Default (Integer (Id));
         Slots (Integer (Id)).Status := CRC_Error;
         Outcome := CRC_Error;
         toolkit.logs.logger.Put_Line
           ("CRC mismatch for " & Key & ", using default",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      for I in 1 .. Pay_Len loop
         Shadows (Integer (Id)) (Storage_Offset (I)) :=
           Buf (Buf'First + 19 + Storage_Offset (I));
      end loop;
      Slots (Integer (Id)).CRC := U32_At (Buf, 20 + Max_Payload);
      Slots (Integer (Id)).Status := Restored;
      Outcome := Restored;
   end Apply_Record;

   procedure Pack_Record (Index : Positive; Buf : out Storage_Array) is
      Slot    : Slot_Record renames Slots (Index);
      CRC_Buf : Storage_Array (1 .. 16 + 2 + Max_Payload);
      N       : Storage_Offset := 0;
      Pay_Len : constant Natural := Slot.Length;
      CRC     : Unsigned_32;
   begin
      Buf := (others => 16#FF#);
      for I in 1 .. Slot.Key.Length loop
         Buf (Buf'First + Storage_Offset (I - 1)) :=
           Storage_Element (Character'Pos (Slot.Key.Text (I)));
      end loop;
      Buf (Buf'First + 16) := Storage_Element (Slot.Key.Length);
      Buf (Buf'First + 17) := Storage_Element (Pay_Len);
      for I in 1 .. Pay_Len loop
         Buf (Buf'First + 19 + Storage_Offset (I)) :=
           Shadows (Index) (Storage_Offset (I));
      end loop;

      for I in 0 .. 15 loop
         N := N + 1;
         CRC_Buf (N) := Buf (Buf'First + Storage_Offset (I));
      end loop;
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 16);
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 17);
      for I in 1 .. Pay_Len loop
         N := N + 1;
         CRC_Buf (N) := Shadows (Index) (Storage_Offset (I));
      end loop;
      CRC := CRC_Of_Bytes (CRC_Buf (1 .. N));
      Put_U32 (Buf, 20 + Max_Payload, CRC);
      Slots (Index).CRC := CRC;
   end Pack_Record;

   function Contents_CRC (N : Natural) return Unsigned_32 is
      Last : constant Storage_Offset := Storage_Offset (N * Record_Size);
   begin
      if N = 0 then
         return toolkit.crc.Calculate (Unsigned_32'(0));
      end if;
      return CRC_Of_Bytes (Image (1 .. Last));
   end Contents_CRC;

   procedure Remember_Header is
   begin
      Created_At := Get_Stamp (Header, Off_Created);
      Commit_At := Get_Stamp (Header, Off_Last_Commit);
      Seq := U32_At (Header, Off_Sequence);
      Contents := U32_At (Header, Off_Contents);
      Created_Known := True;
   end Remember_Header;

   function Bank_Contents_OK (Bank : Unsigned_32) return Boolean is
      N : constant Natural := Natural (U16_At (Header, Off_Occupied));
      Stored : constant Unsigned_32 := U32_At (Header, Off_Contents);
   begin
      if N > Max_Slots then
         return False;
      end if;
      for I in 1 .. N loop
         toolkit.flash.Read
           (Record_Address (Bank, I - 1),
            Image (1 + Storage_Offset ((I - 1) * Record_Size)
                   .. Storage_Offset (I * Record_Size)));
      end loop;
      return Stored = Contents_CRC (N);
   end Bank_Contents_OK;

   procedure Load_Records (Bank : Unsigned_32) is
      N  : constant Natural := Natural (U16_At (Header, Off_Occupied));
      St : Slot_Status;
      Seen : array (1 .. Max_Slots) of Boolean := (others => False);
   begin
      for I in 1 .. Count loop
         Load_Default (I);
      end loop;
      for I in 1 .. N loop
         Scratch :=
           Image (1 + Storage_Offset ((I - 1) * Record_Size)
                  .. Storage_Offset (I * Record_Size));
         Apply_Record (Scratch, St);
         declare
            Id : constant Slot_Id := Find (Record_Key (Scratch));
         begin
            if Id /= 0 then
               Seen (Integer (Id)) := True;
            end if;
         end;
      end loop;
      for I in 1 .. Count loop
         if not Seen (I) then
            Load_Default (I);
            toolkit.logs.logger.Put_Line
              ("no stored record for " & Key_Of (Slot_Id (I))
               & ", using default",
               level => toolkit.logs.WARNING, source => myname);
         end if;
      end loop;
   end Load_Records;

   procedure Write_Snapshot (Outcome : out toolkit.flash.Status) is
      Target : Unsigned_32;
      Addr   : Unsigned_32;
      Input  : Storage_Array (1 .. 60);
   begin
      if Mismatch_Boot then
         Outcome := toolkit.flash.Rejected;
         return;
      end if;
      if Active = Bank_A_Start then
         Target := Bank_B_Start;
      else
         Target := Bank_A_Start;
      end if;

      if not Created_Known then
         Created_At := Now;
         Created_Known := True;
      end if;
      Commit_At := Now;

      for I in 1 .. Count loop
         Pack_Record
           (I,
            Image (1 + Storage_Offset ((I - 1) * Record_Size)
                   .. Storage_Offset (I * Record_Size)));
      end loop;
      Contents := Contents_CRC (Count);

      Header := (others => 0);
      Header (1) := Storage_Element (Magic_0);
      Header (2) := Storage_Element (Magic_1);
      Header (3) := Storage_Element (Magic_2);
      Header (4) := Storage_Element (Magic_3);
      Put_U16 (Header, Off_Version, Design_Version);
      Put_U16 (Header, Off_Flags, 0);
      for I in 1 .. Db_Name.Length loop
         Header (Header'First + Off_Name + Storage_Offset (I - 1)) :=
           Storage_Element (Character'Pos (Db_Name.Text (I)));
      end loop;
      Put_Stamp (Header, Off_Created, Created_At);
      Put_U32 (Header, Off_Sequence, Seq + 1);
      Put_U16 (Header, Off_Available, Unsigned_16 (Max_Slots));
      Put_U16 (Header, Off_Occupied, Unsigned_16 (Count));
      Put_U32 (Header, Off_Contents, Contents);
      Put_Stamp (Header, Off_Last_Commit, Commit_At);
      Input := Header_CRC_Input (Header);
      Put_U32 (Header, Off_Header_CRC, CRC_Of_Bytes (Input));

      Erase_Bank (Target, Outcome);
      if Outcome /= toolkit.flash.OK then
         return;
      end if;
      toolkit.flash.Begin_Program (Outcome);
      if Outcome /= toolkit.flash.OK then
         return;
      end if;
      Program_Window (Target, Header, Outcome);
      if Outcome /= toolkit.flash.OK then
         toolkit.flash.End_Program;
         return;
      end if;
      Addr := Target + Header_Size;
      for I in 1 .. Count loop
         Scratch :=
           Image (1 + Storage_Offset ((I - 1) * Record_Size)
                  .. Storage_Offset (I * Record_Size));
         Program_Window (Addr, Scratch, Outcome);
         if Outcome /= toolkit.flash.OK then
            toolkit.flash.End_Program;
            return;
         end if;
         Addr := Addr + Record_Size;
      end loop;
      toolkit.flash.End_Program;

      if not Structural_OK (Target) then
         Outcome := toolkit.flash.Failed;
         return;
      end if;
      Active := Target;
      Seq := Seq + 1;
      Outcome := toolkit.flash.OK;
      Publish_Info;
   end Write_Snapshot;

   procedure Wipe (Reason : String) is
      Outcome : toolkit.flash.Status;
   begin
      toolkit.logs.logger.Put_Line
        ("wiping NOVRAM: " & Reason, level => toolkit.logs.WARNING,
         source => myname);
      Erase_Bank (Bank_A_Start, Outcome);
      Erase_Bank (Bank_B_Start, Outcome);
      Active := 0;
      Seq := 0;
      Contents := 0;
      Created_Known := False;
      Empty_Boot := True;
      Wiped_Boot := True;
      Mismatch_Boot := False;
      Mismatch_At := 0;
      Stored_Db := (Length => 0, Text => (others => ' '));
      Stored_Ver := 0;
      Stored_Fl := 0;
      for I in 1 .. Count loop
         Load_Default (I);
      end loop;
      Write_Snapshot (Outcome);
      if Outcome /= toolkit.flash.OK then
         toolkit.logs.logger.Put_Line
           ("wipe snapshot failed: " & Outcome'Image,
            level => toolkit.logs.ERROR, source => myname);
      end if;
   end Wipe;

   procedure Adopt (Bank : Unsigned_32) is
   begin
      toolkit.flash.Read (Bank, Header);
      Remember_Header;
      Active := Bank;
      Empty_Boot := False;
      Load_Records (Bank);
      toolkit.logs.logger.Put_Line
        ("NOVRAM " & Db_Name.Text (1 .. Db_Name.Length)
         & " v" & Design_Version'Image
         & " bank" & Bank'Image
         & " sequence" & Seq'Image
         & " slots" & Count'Image & "/" & Natural'(Max_Slots)'Image,
         source => myname);
      Publish_Info;
   end Adopt;

   --  Load this bank when its header matches this firmware and the
   --  contents CRC matches the records. Header is left as read by
   --  Structural_OK; Bank_Contents_OK fills Image.
   function Try_Adopt (Bank : Unsigned_32) return Boolean is
   begin
      if not Structural_OK (Bank) or else not Compatible then
         return False;
      end if;
      if not Bank_Contents_OK (Bank) then
         return False;
      end if;
      Adopt (Bank);
      return True;
   end Try_Adopt;

   function Incompatible (Bank : Unsigned_32) return Boolean is
   begin
      return Structural_OK (Bank) and then not Compatible;
   end Incompatible;

   procedure Capture_Stored_Header is
      Last : Natural := 0;
   begin
      Stored_Ver := U16_At (Header, Off_Version);
      Stored_Fl := U16_At (Header, Off_Flags);
      Stored_Db := (Length => 0, Text => (others => ' '));
      for I in 0 .. Max_Key - 1 loop
         exit when Header (Header'First + Off_Name + Storage_Offset (I)) = 0;
         Last := I + 1;
         Stored_Db.Text (Last) :=
           Character'Val
             (Header (Header'First + Off_Name + Storage_Offset (I)));
      end loop;
      Stored_Db.Length := Last;
   end Capture_Stored_Header;

   procedure Hold_Mismatch (Bank : Unsigned_32) is
   begin
      toolkit.flash.Read (Bank, Header);
      Capture_Stored_Header;
      Mismatch_Boot := True;
      Mismatch_At := Bank;
      Empty_Boot := False;
      Wiped_Boot := False;
      Active := 0;
      Seq := 0;
      Contents := 0;
      for I in 1 .. Count loop
         Load_Default (I);
         Slots (I).Status := Mismatch;
      end loop;
      toolkit.logs.logger.Put_Line
        ("NOVRAM mismatch: stored version"
         & Stored_Ver'Image
         & " name "
         & Stored_Db.Text (1 .. Stored_Db.Length)
         & " flags"
         & Stored_Fl'Image
         & "; firmware expects version"
         & Design_Version'Image
         & " name "
         & Db_Name.Text (1 .. Db_Name.Length)
         & " flags 0. Banks left intact. Further operations fail until"
         & " nv defaults.",
         level => toolkit.logs.ERROR, source => myname);
      if Stored_Ver /= Design_Version then
         toolkit.logs.logger.Put_Line
           ("mismatch reason: design version",
            level => toolkit.logs.ERROR, source => myname);
      end if;
      if Stored_Db.Length /= Db_Name.Length
        or else Stored_Db.Text (1 .. Stored_Db.Length)
          /= Db_Name.Text (1 .. Db_Name.Length)
      then
         toolkit.logs.logger.Put_Line
           ("mismatch reason: database name",
            level => toolkit.logs.ERROR, source => myname);
      end if;
      if Stored_Fl /= 0 then
         toolkit.logs.logger.Put_Line
           ("mismatch reason: flags",
            level => toolkit.logs.ERROR, source => myname);
      end if;
      Publish_Info;
   end Hold_Mismatch;

   procedure Initialize (Name : String := "disco") is
      A_OK, B_OK : Boolean;
      A_Seq, B_Seq : Unsigned_32 := 0;
      Outcome : toolkit.flash.Status;
      First, Second : Unsigned_32;
   begin
      if Ready then
         return;
      end if;
      if Name'Length = 0 or else Name'Length > Max_Key then
         toolkit.logs.logger.Put_Line
           ("database name rejected, using disco",
            level => toolkit.logs.ERROR, source => myname);
      else
         Db_Name.Length := Name'Length;
         Db_Name.Text := (others => ' ');
         Db_Name.Text (1 .. Name'Length) := Name;
      end if;

      A_OK := Structural_OK (Bank_A_Start);
      if A_OK then
         A_Seq := U32_At (Header, Off_Sequence);
      end if;
      B_OK := Structural_OK (Bank_B_Start);
      if B_OK then
         B_Seq := U32_At (Header, Off_Sequence);
      end if;

      if not A_OK and not B_OK then
         toolkit.logs.logger.Put_Line
           ("NOVRAM empty or erased (0xFF); loading defaults",
            level => toolkit.logs.WARNING, source => myname);
         Empty_Boot := True;
         for I in 1 .. Count loop
            Load_Default (I);
         end loop;
         Write_Snapshot (Outcome);
         Ready := True;
         Publish_Info;
         return;
      end if;

      if A_OK and then (not B_OK or else A_Seq >= B_Seq) then
         First := Bank_A_Start;
         Second := Bank_B_Start;
      else
         First := Bank_B_Start;
         Second := Bank_A_Start;
      end if;

      if Try_Adopt (First) or else Try_Adopt (Second) then
         Ready := True;
         return;
      end if;

      if Incompatible (First) then
         Hold_Mismatch (First);
      elsif Incompatible (Second) then
         Hold_Mismatch (Second);
      else
         Wipe ("contents CRC failed");
      end if;
      Ready := True;
   end Initialize;

   procedure Recall
     (Slot    : Slot_Id;
      Dest    : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status)
   is
      Buf : Storage_Array (1 .. Record_Size);
      Found : Boolean := False;
      N : Natural;
   begin
      if not Ready then
         Initialize;
      end if;
      Outcome := Uninitialized;
      if Slot = 0 or else Length /= Slots (Integer (Slot)).Length then
         return;
      end if;
      if Mismatch_Boot then
         Load_Default (Integer (Slot));
         Slots (Integer (Slot)).Status := Mismatch;
         Outcome := Mismatch;
         Store_Bytes
           (Shadows (Integer (Slot)) (1 .. Storage_Offset (Length)), Dest);
         return;
      end if;

      if Active /= 0 and then Structural_OK (Active) and then Compatible then
         N := Natural (U16_At (Header, Off_Occupied));
         for I in 1 .. N loop
            toolkit.flash.Read (Record_Address (Active, I - 1), Buf);
            if Record_Key (Buf) = Key_Of (Slot) then
               Apply_Record (Buf, Outcome);
               Found := True;
               exit;
            end if;
         end loop;
      end if;
      if not Found then
         Load_Default (Integer (Slot));
         Outcome := Defaulted;
      end if;
      Store_Bytes
        (Shadows (Integer (Slot)) (1 .. Storage_Offset (Length)), Dest);
   end Recall;

   procedure Commit_Value
     (Slot    : Slot_Id;
      Source  : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status)
   is
      Bytes : Storage_Array (1 .. Storage_Offset (Length));
      Flash_Outcome : toolkit.flash.Status;
   begin
      if not Ready then
         Initialize;
      end if;
      Outcome := Uninitialized;
      if Slot = 0 or else Length /= Slots (Integer (Slot)).Length then
         return;
      end if;
      if Mismatch_Boot then
         Slots (Integer (Slot)).Status := Mismatch;
         Outcome := Mismatch;
         toolkit.logs.logger.Put_Line
           ("persist refused for " & Key_Of (Slot)
            & ": NOVRAM mismatch; banks left intact",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      Copy_Bytes (Source, Bytes);
      Shadows (Integer (Slot)) (1 .. Bytes'Length) := Bytes;
      Write_Snapshot (Flash_Outcome);
      if Flash_Outcome /= toolkit.flash.OK then
         Slots (Integer (Slot)).Status := Persist_Failed;
         Outcome := Persist_Failed;
         toolkit.logs.logger.Put_Line
           ("persist failed for " & Key_Of (Slot) & ": "
            & Flash_Outcome'Image,
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      Slots (Integer (Slot)).Status := Restored;
      Outcome := Restored;
   end Commit_Value;

   procedure Verify_All is
      St : Slot_Status;
      Dummy : Storage_Array (1 .. Max_Payload);
   begin
      if not Ready then
         Initialize;
      end if;
      if Mismatch_Boot then
         toolkit.logs.logger.Put_Line
           ("verify refused: NOVRAM mismatch; banks left intact",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      for I in 1 .. Count loop
         Recall (Slot_Id (I), Dummy'Address, Slots (I).Length, St);
         toolkit.logs.logger.Put_Line
           (Key_Of (Slot_Id (I)) & " " & St'Image
            & " crc=" & CRC_Of (Slot_Id (I))'Image,
            source => myname);
      end loop;
   end Verify_All;

   procedure Restore_Defaults is
   begin
      if not Ready then
         Initialize;
      end if;
      Wipe ("defaults requested");
   end Restore_Defaults;

   procedure Corrupt (Slot : Slot_Id; Outcome : out Flash_Status) is
      Buf  : Storage_Array (1 .. Record_Size);
      Addr : Unsigned_32;
      N    : Natural;
      F    : toolkit.flash.Status;
   begin
      Outcome := Failed;
      if not Ready then
         Initialize;
      end if;
      if Mismatch_Boot then
         Outcome := Rejected;
         toolkit.logs.logger.Put_Line
           ("corrupt refused: NOVRAM mismatch; banks left intact",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      if Slot = 0 or else Active = 0 then
         Outcome := Rejected;
         return;
      end if;
      if not Structural_OK (Active) then
         return;
      end if;
      N := Natural (U16_At (Header, Off_Occupied));
      for I in 1 .. N loop
         Addr := Record_Address (Active, I - 1);
         toolkit.flash.Read (Addr, Buf);
         if Record_Key (Buf) = Key_Of (Slot) then
            Corrupt_Byte (Addr + 20, F);
            Outcome := To_Flash_Status (F);
            return;
         end if;
      end loop;
      Outcome := Rejected;
   end Corrupt;

end toolkit.novram;
