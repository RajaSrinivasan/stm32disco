------------------------------------------------------------------------------
--  Link-time memory layout of the running STM32F407VG image.
--
--  The boundaries come from the linker symbols of the runtime common-ROM.ld
--  or of etc/novram_rom.ld. Each symbol is imported and its address is used
--  as the value, as in the former novram_map package. Nothing is read from
--  the memory itself by this package.
--
--  The image starts at 16#0800_0000#. The runtime symbol __vectors is the
--  second, tasking vector table in .text, not the start of flash, so it is
--  not used here.
------------------------------------------------------------------------------

with Interfaces; use Interfaces;

package toolkit.memmap is
   pragma SPARK_Mode (Off);

   Flash_Start : constant Unsigned_32 := 16#0800_0000#;
   Ram_Start   : constant Unsigned_32 := 16#2000_0000#;
   Ccm_Start   : constant Unsigned_32 := 16#1000_0000#;

   Full_Flash_Size : constant Unsigned_32 := 1024 * 1024;
   Ram_Size        : constant Unsigned_32 := 128 * 1024;
   Ccm_Size        : constant Unsigned_32 := 64 * 1024;

   type Segment_Id is
     (Code_Const,       --  flash start .. __rom_end (combined row)
      Text,             --  flash start .. __text_end (NOVRAM script only)
      Flash_Other,      --  __text_end .. __rodata_start (NOVRAM script only)
      Rodata,           --  __rodata_start .. __rom_end (NOVRAM script only)
      Data_Ram,         --  .data in RAM, flash copy at __data_load
      Data_Flash,       --  flash copy of .data
      Ccmdata,          --  .ccmdata in CCM RAM, flash copy at __ccmdata_load
      Ccmdata_Flash,    --  flash copy of .ccmdata
      Bss,
      Irq_Stacks,
      Main_Stack,
      Heap);

   Max_Name : constant := 16;
   --  Longest name is ".ccmdata (flash)" (16 characters).

   subtype Name_String is String (1 .. Max_Name);

   type Segment is record
      Id         : Segment_Id := Code_Const;
      Name       : Name_String := (others => ' ');
      Start      : Unsigned_32 := 0;
      Size       : Unsigned_32 := 0;
      --  Flash address of the initial contents, for Data_Ram and Ccmdata.
      Has_Load   : Boolean := False;
      Load       : Unsigned_32 := 0;
      --  True for contents that do not change while the program runs.
      Stable     : Boolean := False;
      --  True for the flash copies of .data and .ccmdata.
      Flash_Copy : Boolean := False;
   end record;

   Max_Segments : constant := 12;
   type Segment_List is array (1 .. Max_Segments) of Segment;

   type Segment_Table is record
      Items : Segment_List;
      Count : Natural := 0;
   end record;

   function Split_Available return Boolean;
   --  True when the image was linked with a script that defines __text_end
   --  and __rodata_start (etc/novram_rom.ld).

   function Layout return Segment_Table;
   --  Rows shown by memuse: code+const, or .text, flash other (if nonempty)
   --  and .rodata when split; then .data (ram), .ccmdata, .bss, irq stacks,
   --  main stack and heap (free).

   function Crc_Layout return Segment_Table;
   --  Rows used by memcrc: Layout plus the flash copies of .data and
   --  .ccmdata, each right after the RAM row it initializes.

   function Code_Range return Segment;
   --  The whole code and constants range, flash start .. __rom_end,
   --  whether or not the layout is split.

   function Key (Id : Segment_Id) return String;
   --  Single-word name accepted by memcrc.

   function Find (Table : Segment_Table; Name : String; Index : out Natural)
      return Boolean;
   --  Look up a memcrc key in Table. Index is 0 when not found.

   function Last_Byte (Item : Segment) return Unsigned_32
   with Pre => Item.Size > 0;
   --  Inclusive end address: Start + Size - 1.

   type Usage is record
      Flash_Used  : Unsigned_32 := 0;
      Flash_Limit : Unsigned_32 := Full_Flash_Size;
      Ram_Used    : Unsigned_32 := 0;
      Ram_Limit   : Unsigned_32 := Ram_Size;
      Ccm_Used    : Unsigned_32 := 0;
      Ccm_Limit   : Unsigned_32 := Ccm_Size;
   end record;

   function Memory_Usage return Usage;
   --  Flash_Used runs from flash start through the flash copy of .ccmdata.
   --  Flash_Limit is __code_flash_end - flash start when that symbol exists
   --  (768 KiB with the NOVRAM script), otherwise the full 1 MiB.
   --  Ram_Used runs from the start of RAM through __heap_start.

end toolkit.memmap;
