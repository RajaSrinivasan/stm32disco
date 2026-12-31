with System.Storage_Elements; use System.Storage_Elements;

package body toolkit.memmap is

   --  Linker symbols. The value of each symbol is the address of the
   --  imported marker; the marker itself is never read.

   type Marker is new Unsigned_8;

   --  No helper function takes a marker as a parameter: a by-copy parameter
   --  would make 'Address refer to the copy. Each use takes the address of
   --  the imported object itself.

   function Addr (A : System.Address) return Unsigned_32
   is (Unsigned_32 (To_Integer (A)));

   Rom_End_Mark : Marker;
   pragma Import (C, Rom_End_Mark, "__rom_end");
   Data_Start_Mark : Marker;
   pragma Import (C, Data_Start_Mark, "__data_start");
   Data_End_Mark : Marker;
   pragma Import (C, Data_End_Mark, "__data_end");
   Data_Load_Mark : Marker;
   pragma Import (C, Data_Load_Mark, "__data_load");
   Ccm_Start_Mark : Marker;
   pragma Import (C, Ccm_Start_Mark, "__ccmdata_start");
   Ccm_End_Mark : Marker;
   pragma Import (C, Ccm_End_Mark, "__ccmdata_end");
   Ccm_Load_Mark : Marker;
   pragma Import (C, Ccm_Load_Mark, "__ccmdata_load");
   Bss_Start_Mark : Marker;
   pragma Import (C, Bss_Start_Mark, "__bss_start");
   Bss_End_Mark : Marker;
   pragma Import (C, Bss_End_Mark, "__bss_end");
   Irq_Start_Mark : Marker;
   pragma Import (C, Irq_Start_Mark, "__interrupt_stack_start");
   Irq_End_Mark : Marker;
   pragma Import (C, Irq_End_Mark, "__interrupt_stack_end");
   Stack_Start_Mark : Marker;
   pragma Import (C, Stack_Start_Mark, "__stack_start");
   Stack_End_Mark : Marker;
   pragma Import (C, Stack_End_Mark, "__stack_end");
   Heap_Start_Mark : Marker;
   pragma Import (C, Heap_Start_Mark, "__heap_start");
   Heap_End_Mark : Marker;
   pragma Import (C, Heap_End_Mark, "__heap_end");

   --  Optional symbols, defined only by etc/novram_rom.ld. When absent the
   --  weak symbol resolves to address 0.

   Text_End_Mark : Marker;
   pragma Import (C, Text_End_Mark, "__text_end");
   pragma Weak_External (Text_End_Mark);
   Rodata_Start_Mark : Marker;
   pragma Import (C, Rodata_Start_Mark, "__rodata_start");
   pragma Weak_External (Rodata_Start_Mark);
   Code_Flash_End_Mark : Marker;
   pragma Import (C, Code_Flash_End_Mark, "__code_flash_end");
   pragma Weak_External (Code_Flash_End_Mark);

   function Pad (Text : String) return Name_String is
      Result : Name_String := (others => ' ');
   begin
      Result (1 .. Text'Length) := Text;
      return Result;
   end Pad;

   procedure Add
     (Table      : in out Segment_Table;
      Id         : Segment_Id;
      Name       : String;
      Start      : Unsigned_32;
      Stop       : Unsigned_32;
      Stable     : Boolean;
      Has_Load   : Boolean := False;
      Load       : Unsigned_32 := 0;
      Flash_Copy : Boolean := False)
   is
   begin
      Table.Count := Table.Count + 1;
      Table.Items (Table.Count) :=
        (Id         => Id,
         Name       => Pad (Name),
         Start      => Start,
         Size       => (if Stop > Start then Stop - Start else 0),
         Has_Load   => Has_Load,
         Load       => Load,
         Stable     => Stable,
         Flash_Copy => Flash_Copy);
   end Add;

   ---------------------
   -- Split_Available --
   ---------------------

   function Split_Available return Boolean is
     (Addr (Text_End_Mark'Address) /= 0
      and then Addr (Rodata_Start_Mark'Address) /= 0);

   ----------------
   -- Code_Range --
   ----------------

   function Code_Range return Segment is
      Stop : constant Unsigned_32 := Addr (Rom_End_Mark'Address);
   begin
      return
        (Id         => Code_Const,
         Name       => Pad ("code+const"),
         Start      => Flash_Start,
         Size       => Stop - Flash_Start,
         Has_Load   => False,
         Load       => 0,
         Stable     => True,
         Flash_Copy => False);
   end Code_Range;

   ------------
   -- Layout --
   ------------

   function Layout return Segment_Table is
      T          : Segment_Table;
      Rom_End    : constant Unsigned_32 := Addr (Rom_End_Mark'Address);
      Data_Start : constant Unsigned_32 := Addr (Data_Start_Mark'Address);
      Data_End   : constant Unsigned_32 := Addr (Data_End_Mark'Address);
      Ccm_Begin  : constant Unsigned_32 := Addr (Ccm_Start_Mark'Address);
      Ccm_End    : constant Unsigned_32 := Addr (Ccm_End_Mark'Address);
   begin
      if Split_Available then
         declare
            Text_End     : constant Unsigned_32 :=
              Addr (Text_End_Mark'Address);
            Rodata_Start : constant Unsigned_32 :=
              Addr (Rodata_Start_Mark'Address);
         begin
            Add (T, Text, ".text", Flash_Start, Text_End, Stable => True);
            if Rodata_Start > Text_End then
               Add (T, Flash_Other, "flash other", Text_End, Rodata_Start,
                    Stable => True);
            end if;
            Add (T, Rodata, ".rodata", Rodata_Start, Rom_End, Stable => True);
         end;
      else
         Add (T, Code_Const, "code+const", Flash_Start, Rom_End,
              Stable => True);
      end if;

      Add (T, Data_Ram, ".data (ram)", Data_Start, Data_End,
           Stable   => False,
           Has_Load => Data_End > Data_Start,
           Load     => Addr (Data_Load_Mark'Address));
      Add (T, Ccmdata, ".ccmdata", Ccm_Begin, Ccm_End,
           Stable   => False,
           Has_Load => Ccm_End > Ccm_Begin,
           Load     => Addr (Ccm_Load_Mark'Address));
      Add (T, Bss, ".bss",
           Addr (Bss_Start_Mark'Address), Addr (Bss_End_Mark'Address),
           Stable => False);
      Add (T, Irq_Stacks, "irq stacks",
           Addr (Irq_Start_Mark'Address), Addr (Irq_End_Mark'Address),
           Stable => False);
      Add (T, Main_Stack, "main stack",
           Addr (Stack_Start_Mark'Address), Addr (Stack_End_Mark'Address),
           Stable => False);
      Add (T, Heap, "heap (free)",
           Addr (Heap_Start_Mark'Address), Addr (Heap_End_Mark'Address),
           Stable => False);
      return T;
   end Layout;

   ----------------
   -- Crc_Layout --
   ----------------

   function Crc_Layout return Segment_Table is
      Base      : constant Segment_Table := Layout;
      T         : Segment_Table;
      Item      : Segment;
      Data_Copy : constant Unsigned_32 := Addr (Data_Load_Mark'Address);
      Ccm_Copy  : constant Unsigned_32 := Addr (Ccm_Load_Mark'Address);
   begin
      for I in 1 .. Base.Count loop
         Item := Base.Items (I);
         T.Count := T.Count + 1;
         T.Items (T.Count) := Item;
         if Item.Id = Data_Ram then
            Add (T, Data_Flash, ".data (flash)",
                 Data_Copy, Data_Copy + Item.Size,
                 Stable => True, Flash_Copy => True);
         elsif Item.Id = Ccmdata then
            Add (T, Ccmdata_Flash, ".ccmdata (flash)",
                 Ccm_Copy, Ccm_Copy + Item.Size,
                 Stable => True, Flash_Copy => True);
         end if;
      end loop;
      return T;
   end Crc_Layout;

   ---------
   -- Key --
   ---------

   function Key (Id : Segment_Id) return String is
   begin
      case Id is
         when Code_Const    => return "code";
         when Text          => return "text";
         when Flash_Other   => return "other";
         when Rodata        => return "rodata";
         when Data_Ram      => return "data";
         when Data_Flash    => return "data-flash";
         when Ccmdata       => return "ccmdata";
         when Ccmdata_Flash => return "ccmdata-flash";
         when Bss           => return "bss";
         when Irq_Stacks    => return "irq";
         when Main_Stack    => return "stack";
         when Heap          => return "heap";
      end case;
   end Key;

   ----------
   -- Find --
   ----------

   function Find (Table : Segment_Table; Name : String; Index : out Natural)
      return Boolean
   is
   begin
      Index := 0;
      for I in 1 .. Table.Count loop
         if Key (Table.Items (I).Id) = Name then
            Index := I;
            return True;
         end if;
      end loop;
      return False;
   end Find;

   ---------------
   -- Last_Byte --
   ---------------

   function Last_Byte (Item : Segment) return Unsigned_32 is
     (Item.Start + Item.Size - 1);

   ------------------
   -- Memory_Usage --
   ------------------

   function Memory_Usage return Usage is
      U        : Usage;
      Ccm_Stop : constant Unsigned_32 :=
        Addr (Ccm_Load_Mark'Address)
        + (Addr (Ccm_End_Mark'Address) - Addr (Ccm_Start_Mark'Address));
      Code_End : constant Unsigned_32 := Addr (Code_Flash_End_Mark'Address);
   begin
      U.Flash_Used := Ccm_Stop - Flash_Start;
      if Code_End /= 0 then
         U.Flash_Limit := Code_End - Flash_Start;
      end if;
      U.Ram_Used := Addr (Heap_Start_Mark'Address) - Ram_Start;
      U.Ccm_Used :=
        Addr (Ccm_End_Mark'Address) - Addr (Ccm_Start_Mark'Address);
      return U;
   end Memory_Usage;

end toolkit.memmap;
