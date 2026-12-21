with System.Storage_Elements; use System.Storage_Elements;

with toolkit.crc;
with toolkit.logs;
with Flash_IF;

package body Novram is
   pragma SPARK_Mode (Off);
   use type Flash_IF.Status;

   myname : constant toolkit.logs.Source_Name_Type := "novram";

   Header_Size : constant := 16;
   Record_Size : constant := 56;  --  16 key + 2 lens + 32 payload + 4 CRC, padded
   Magic_0     : constant Unsigned_8 := Character'Pos ('N');
   Magic_1     : constant Unsigned_8 := Character'Pos ('V');
   Magic_2     : constant Unsigned_8 := Character'Pos ('R');
   Magic_3     : constant Unsigned_8 := Character'Pos ('M');

   Slots : array (1 .. Max_Slots) of Slot_Record;
   Count : Natural := 0;
   Ready : Boolean := False;
   Empty_Boot : Boolean := False;
   Active : Unsigned_32 := 0;
   Seq    : Unsigned_32 := 0;

   Scratch : Storage_Array (1 .. Record_Size);
   Header  : Storage_Array (1 .. Header_Size);

   function To_Flash_Status (S : Flash_IF.Status) return Flash_Status is
   begin
      case S is
         when Flash_IF.OK       => return OK;
         when Flash_IF.Failed   => return Failed;
         when Flash_IF.Rejected => return Rejected;
         when Flash_IF.Timeout  => return Timeout;
      end case;
   end To_Flash_Status;

   function Initialized return Boolean is (Ready);
   function Active_Bank return Unsigned_32 is (Active);
   function Sequence return Unsigned_32 is (Seq);
   function First_Boot return Boolean is (Empty_Boot);
   function Registered_Count return Natural is (Count);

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
     (Key           : String;
      Kind          : Value_Kind;
      Default_Addr  : System.Address;
      Shadow_Addr   : System.Address;
      Length        : Natural;
      Slot          : out Slot_Id)
   is
   begin
      Slot := 0;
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
      Slots (Count).Default_Addr := Default_Addr;
      Slots (Count).Shadow_Addr := Shadow_Addr;
      Slots (Count).Status := Uninitialized;

      declare
         Default_Bytes : Storage_Array (1 .. Storage_Offset (Length));
      begin
         Copy_Bytes (Default_Addr, Default_Bytes);
         Store_Bytes (Default_Bytes, Shadow_Addr);
      end;
      Slot := Slot_Id (Count);
   end Register;

   function U32_At (Buf : Storage_Array; Offset : Storage_Offset)
     return Unsigned_32
   is
     (Unsigned_32 (Buf (Buf'First + Offset))
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 1)), 8)
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 2)), 16)
      or Shift_Left (Unsigned_32 (Buf (Buf'First + Offset + 3)), 24));

   procedure Put_U32
     (Buf : in out Storage_Array;
      Offset : Storage_Offset;
      Value : Unsigned_32)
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

   function Header_Valid (Bank : Unsigned_32) return Boolean is
      Stored : Unsigned_32;
      Computed : Unsigned_32;
      Body_Bytes : Storage_Array (1 .. 12);
   begin
      Flash_IF.Read (Bank, Header);
      if Unsigned_8 (Header (1)) /= Magic_0
        or else Unsigned_8 (Header (2)) /= Magic_1
        or else Unsigned_8 (Header (3)) /= Magic_2
        or else Unsigned_8 (Header (4)) /= Magic_3
      then
         return False;
      end if;
      Body_Bytes := Header (1 .. 12);
      Stored := U32_At (Header, 12);
      Computed := CRC_Of_Bytes (Body_Bytes);
      return Stored = Computed;
   end Header_Valid;

   function Header_Sequence (Bank : Unsigned_32) return Unsigned_32 is
   begin
      Flash_IF.Read (Bank, Header);
      return U32_At (Header, 4);
   end Header_Sequence;

   function Header_Count (Bank : Unsigned_32) return Natural is
   begin
      Flash_IF.Read (Bank, Header);
      return Natural (Unsigned_16 (Header (9))
        or Shift_Left (Unsigned_16 (Header (10)), 8));
   end Header_Count;

   function Record_Address (Bank : Unsigned_32; Index : Natural)
     return Unsigned_32
   is
     (Bank + Unsigned_32 (Header_Size + Index * Record_Size));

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
      Stored := U32_At (Buf, 52);
      return Stored = CRC_Of_Bytes (CRC_Buf (1 .. N));
   end Record_CRC_Valid;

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

   procedure Load_Default (Slot : Slot_Record) is
      Bytes : Storage_Array (1 .. Storage_Offset (Slot.Length));
   begin
      Copy_Bytes (Slot.Default_Addr, Bytes);
      Store_Bytes (Bytes, Slot.Shadow_Addr);
   end Load_Default;

   procedure Apply_Record (Buf : Storage_Array; Outcome : out Slot_Status) is
      Key : constant String := Record_Key (Buf);
      Id  : constant Slot_Id := Find (Key);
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
         Load_Default (Slots (Integer (Id)));
         Slots (Integer (Id)).Status := CRC_Error;
         Outcome := CRC_Error;
         toolkit.logs.logger.Put_Line
           ("CRC mismatch for " & Key & ", using default",
            level => toolkit.logs.ERROR, source => myname);
         return;
      end if;
      declare
         Payload : Storage_Array (1 .. Storage_Offset (Pay_Len));
      begin
         for I in Payload'Range loop
            Payload (I) := Buf (Buf'First + 19 + I);
         end loop;
         Store_Bytes (Payload, Slots (Integer (Id)).Shadow_Addr);
      end;
      Slots (Integer (Id)).CRC := U32_At (Buf, 52);
      Slots (Integer (Id)).Status := Restored;
      Outcome := Restored;
   end Apply_Record;

   function Find_Record
     (Bank : Unsigned_32;
      Key  : String;
      Buf  : out Storage_Array) return Boolean
   is
      N : Natural;
   begin
      Buf := (others => 16#FF#);
      if not Header_Valid (Bank) then
         return False;
      end if;
      N := Header_Count (Bank);
      if N > 512 then
         return False;
      end if;
      for I in 0 .. N - 1 loop
         Flash_IF.Read (Record_Address (Bank, I), Buf);
         if Record_Key (Buf) = Key then
            return True;
         end if;
      end loop;
      return False;
   end Find_Record;

   procedure Select_Active_Bank is
      A_OK : constant Boolean := Header_Valid (Flash_IF.Bank_A_Start);
      B_OK : constant Boolean := Header_Valid (Flash_IF.Bank_B_Start);
      A_Seq, B_Seq : Unsigned_32 := 0;
   begin
      if A_OK then
         A_Seq := Header_Sequence (Flash_IF.Bank_A_Start);
      end if;
      if B_OK then
         B_Seq := Header_Sequence (Flash_IF.Bank_B_Start);
      end if;

      if A_OK and B_OK then
         if B_Seq > A_Seq then
            Active := Flash_IF.Bank_B_Start;
            Seq := B_Seq;
         else
            Active := Flash_IF.Bank_A_Start;
            Seq := A_Seq;
         end if;
         Empty_Boot := False;
      elsif A_OK then
         Active := Flash_IF.Bank_A_Start;
         Seq := A_Seq;
         Empty_Boot := False;
      elsif B_OK then
         Active := Flash_IF.Bank_B_Start;
         Seq := B_Seq;
         Empty_Boot := False;
      else
         Active := 0;
         Seq := 0;
         Empty_Boot := True;
      end if;
   end Select_Active_Bank;

   procedure Pack_Record (Slot : Slot_Record; Buf : out Storage_Array) is
      CRC_Buf : Storage_Array (1 .. 16 + 2 + Max_Payload);
      N       : Storage_Offset := 0;
      Payload : Storage_Array (1 .. Storage_Offset (Slot.Length));
      CRC     : Unsigned_32;
   begin
      Buf := (others => 16#FF#);
      for I in 1 .. Slot.Key.Length loop
         Buf (Buf'First + Storage_Offset (I - 1)) :=
           Storage_Element (Character'Pos (Slot.Key.Text (I)));
      end loop;
      Buf (Buf'First + 16) := Storage_Element (Slot.Key.Length);
      Buf (Buf'First + 17) := Storage_Element (Slot.Length);
      Copy_Bytes (Slot.Shadow_Addr, Payload);
      for I in Payload'Range loop
         Buf (Buf'First + 19 + I) := Payload (I);
      end loop;

      for I in 0 .. 15 loop
         N := N + 1;
         CRC_Buf (N) := Buf (Buf'First + Storage_Offset (I));
      end loop;
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 16);
      N := N + 1;
      CRC_Buf (N) := Buf (Buf'First + 17);
      for I in Payload'Range loop
         N := N + 1;
         CRC_Buf (N) := Payload (I);
      end loop;
      CRC := CRC_Of_Bytes (CRC_Buf (1 .. N));
      Put_U32 (Buf, 52, CRC);
   end Pack_Record;

   procedure Write_Snapshot (Outcome : out Flash_IF.Status) is
      Target : Unsigned_32;
      Addr   : Unsigned_32;
      Body_Bytes : Storage_Array (1 .. 12);
      CRC : Unsigned_32;
   begin
      if Active = Flash_IF.Bank_A_Start then
         Target := Flash_IF.Bank_B_Start;
      else
         Target := Flash_IF.Bank_A_Start;
      end if;

      Flash_IF.Erase_Bank (Target, Outcome);
      if Outcome /= Flash_IF.OK then
         return;
      end if;

      Header := (others => 16#FF#);
      Header (1) := Storage_Element (Magic_0);
      Header (2) := Storage_Element (Magic_1);
      Header (3) := Storage_Element (Magic_2);
      Header (4) := Storage_Element (Magic_3);
      Put_U32 (Header, 4, Seq + 1);
      Header (9)  := Storage_Element (Count);
      Header (10) := 0;
      Header (11) := 0;
      Header (12) := 0;
      Body_Bytes := Header (1 .. 12);
      CRC := CRC_Of_Bytes (Body_Bytes);
      Put_U32 (Header, 12, CRC);

      Flash_IF.Begin_Program (Outcome);
      if Outcome /= Flash_IF.OK then
         return;
      end if;
      Flash_IF.Program (Target, Header, Outcome);
      if Outcome /= Flash_IF.OK then
         Flash_IF.End_Program;
         return;
      end if;

      Addr := Target + Header_Size;
      for I in 1 .. Count loop
         Pack_Record (Slots (I), Scratch);
         Flash_IF.Program (Addr, Scratch, Outcome);
         if Outcome /= Flash_IF.OK then
            Flash_IF.End_Program;
            return;
         end if;
         Addr := Addr + Record_Size;
      end loop;
      Flash_IF.End_Program;

      if not Header_Valid (Target) then
         Outcome := Flash_IF.Failed;
         return;
      end if;
      Active := Target;
      Seq := Seq + 1;
      Outcome := Flash_IF.OK;
   end Write_Snapshot;

   procedure Load_From_Active is
      N : Natural;
      St : Slot_Status;
      Seen : array (1 .. Max_Slots) of Boolean := (others => False);
   begin
      for I in 1 .. Count loop
         Load_Default (Slots (I));
         Slots (I).Status := Defaulted;
      end loop;

      if Active = 0 then
         return;
      end if;

      N := Header_Count (Active);
      if N > 512 then
         return;
      end if;
      for I in 0 .. N - 1 loop
         Flash_IF.Read (Record_Address (Active, I), Scratch);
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
            Load_Default (Slots (I));
            Slots (I).Status := Defaulted;
            toolkit.logs.logger.Put_Line
              ("no stored record for " & Key_Of (Slot_Id (I))
               & ", using default",
               level => toolkit.logs.WARNING, source => myname);
         end if;
      end loop;
   end Load_From_Active;

   procedure Initialize is
      Outcome : Flash_IF.Status;
   begin
      if Ready then
         return;
      end if;
      Select_Active_Bank;
      if Empty_Boot then
         toolkit.logs.logger.Put_Line
           ("NOVRAM empty or erased (0xFF); loading defaults",
            level => toolkit.logs.WARNING, source => myname);
         for I in 1 .. Count loop
            Load_Default (Slots (I));
            Slots (I).Status := Defaulted;
         end loop;
         Write_Snapshot (Outcome);
         if Outcome /= Flash_IF.OK then
            toolkit.logs.logger.Put_Line
              ("initial snapshot failed: " & Outcome'Image,
               level => toolkit.logs.ERROR, source => myname);
         end if;
      else
         Load_From_Active;
         toolkit.logs.logger.Put_Line
           ("NOVRAM bank"
            & Active'Image
            & " sequence"
            & Seq'Image,
            source => myname);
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
   begin
      if not Ready then
         Initialize;
      end if;
      Outcome := Uninitialized;
      if Slot = 0 or else Length /= Slots (Integer (Slot)).Length then
         return;
      end if;

      if Active /= 0
        and then Find_Record (Active, Key_Of (Slot), Buf)
      then
         Apply_Record (Buf, Outcome);
      else
         Load_Default (Slots (Integer (Slot)));
         Slots (Integer (Slot)).Status := Defaulted;
         Outcome := Defaulted;
      end if;

      declare
         Bytes : Storage_Array (1 .. Storage_Offset (Length));
      begin
         Copy_Bytes (Slots (Integer (Slot)).Shadow_Addr, Bytes);
         Store_Bytes (Bytes, Dest);
      end;
   end Recall;

   procedure Commit_Value
     (Slot    : Slot_Id;
      Source  : System.Address;
      Length  : Natural;
      Outcome : out Slot_Status)
   is
      Bytes : Storage_Array (1 .. Storage_Offset (Length));
      Flash_Outcome : Flash_IF.Status;
      CRC_Buf : Storage_Array (1 .. 16 + 2 + Max_Payload);
      N : Storage_Offset := 0;
   begin
      if not Ready then
         Initialize;
      end if;
      Outcome := Uninitialized;
      if Slot = 0 or else Length /= Slots (Integer (Slot)).Length then
         return;
      end if;

      Copy_Bytes (Source, Bytes);
      Store_Bytes (Bytes, Slots (Integer (Slot)).Shadow_Addr);

      for I in 1 .. Slots (Integer (Slot)).Key.Length loop
         N := N + 1;
         CRC_Buf (N) := Storage_Element
           (Character'Pos (Slots (Integer (Slot)).Key.Text (I)));
      end loop;
      --  Pad key field to 16 to match the on-Flash CRC input.
      while N < 16 loop
         N := N + 1;
         CRC_Buf (N) := 16#FF#;
      end loop;
      N := N + 1;
      CRC_Buf (N) := Storage_Element (Slots (Integer (Slot)).Key.Length);
      N := N + 1;
      CRC_Buf (N) := Storage_Element (Length);
      for I in Bytes'Range loop
         N := N + 1;
         CRC_Buf (N) := Bytes (I);
      end loop;
      Slots (Integer (Slot)).CRC := CRC_Of_Bytes (CRC_Buf (1 .. N));

      Write_Snapshot (Flash_Outcome);
      if Flash_Outcome /= Flash_IF.OK then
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
      for I in 1 .. Count loop
         Recall
           (Slot_Id (I), Dummy'Address, Slots (I).Length, St);
         toolkit.logs.logger.Put_Line
           (Key_Of (Slot_Id (I)) & " " & St'Image
            & " crc=" & CRC_Of (Slot_Id (I))'Image,
            source => myname);
      end loop;
   end Verify_All;

   procedure Restore_Defaults is
      Outcome : Flash_IF.Status;
   begin
      if not Ready then
         Initialize;
      end if;
      Flash_IF.Erase_Bank (Flash_IF.Bank_A_Start, Outcome);
      Flash_IF.Erase_Bank (Flash_IF.Bank_B_Start, Outcome);
      Active := 0;
      Seq := 0;
      Empty_Boot := True;
      for I in 1 .. Count loop
         Load_Default (Slots (I));
         Slots (I).Status := Defaulted;
      end loop;
      Write_Snapshot (Outcome);
   end Restore_Defaults;

   procedure Corrupt (Slot : Slot_Id; Outcome : out Flash_Status) is
      Buf : Storage_Array (1 .. Record_Size);
      Addr : Unsigned_32;
      N : Natural;
      F : Flash_IF.Status;
   begin
      Outcome := Failed;
      if not Ready then
         Initialize;
      end if;
      if Slot = 0 or else Active = 0 then
         Outcome := Rejected;
         return;
      end if;
      if not Header_Valid (Active) then
         return;
      end if;
      N := Header_Count (Active);
      for I in 0 .. N - 1 loop
         Addr := Record_Address (Active, I);
         Flash_IF.Read (Addr, Buf);
         if Record_Key (Buf) = Key_Of (Slot) then
            --  Flip a payload bit; leave the stored CRC untouched.
            Flash_IF.Corrupt_Byte (Addr + 20, F);
            Outcome := To_Flash_Status (F);
            return;
         end if;
      end loop;
      Outcome := Rejected;
   end Corrupt;

end Novram;
