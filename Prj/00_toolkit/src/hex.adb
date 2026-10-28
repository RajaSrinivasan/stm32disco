-- with Ada.Text_IO; -- use Ada.Text_IO;

package body Hex is
   pragma SPARK_Mode (On);

   use System;

   Nibble_Hex_UC : constant String := "0123456789ABCDEF";
   Nibble_Hex    : constant String := "0123456789abcdef";

   function Value (Arg : Character) return Interfaces.Unsigned_8 is
   begin
      if Arg in '0' .. '9' then
         return
           Interfaces.Unsigned_8 (Character'Pos (Arg) - Character'Pos ('0'));
      end if;
      if Arg in 'a' .. 'f' then
         return
           Interfaces.Unsigned_8
             (10 + Character'Pos (Arg) - Character'Pos ('a'));
      end if;
      if Arg in 'A' .. 'F' then
         return
           Interfaces.Unsigned_8
             (10 + Character'Pos (Arg) - Character'Pos ('A'));
      end if;
      raise format_error with "InvalidHex";
   end Value;

   -- codemd: begin segment=StrBin caption=String to binary
   function Value (Arg : String) return Interfaces.Unsigned_8 is
      use Interfaces;
      Vhigh, Vlow : Interfaces.Unsigned_8;
   begin
      Vhigh := Value (Arg (Arg'First));
      Vlow := Value (Arg (Arg'First + 1));
      return Vhigh * 16 + Vlow;
   end Value;
   -- codemd: end

   -- codemd: begin segment=StrBlock caption=String to a memory block
   function Value (Arg : String) return System.Storage_Elements.Storage_Array
   is
      use System.Storage_Elements;
      use Interfaces;
      result : System.Storage_Elements.Storage_Array (1 .. Arg'Length / 2);
      h, l   : Unsigned_8;
      base   : Integer;
   begin
      for rptr in result'Range loop
         base := Arg'First + 2 * (Integer (rptr) - 1);
         h := Value (Arg (base));
         l := Value (Arg (base + 1));
         result (rptr) := Storage_Element (h * 16 + l);
      end loop;
      return result;
   end Value;
   -- codemd: end

   -- codemd: begin segment=BinHex caption=Binary to hex string
   function Image (bin : Interfaces.Unsigned_8) return String is
      use Interfaces;
      Lnibble : constant Interfaces.Unsigned_8 := bin and 16#0f#;
      Hnibble : constant Interfaces.Unsigned_8 :=
        Interfaces.Shift_Right (bin and 16#f0#, 4);
   begin
      return
        (1 => Nibble_Hex (Integer (Hnibble) + 1),
         2 => Nibble_Hex (Integer (Lnibble) + 1));
   end Image;
   -- codemd: end
   function Image( bin: System.Storage_Elements.Storage_Element ) return String is
      use Interfaces ;
   begin
      return Image( Unsigned_8(bin) );
   end Image ;
   function Image (bin : Interfaces.Unsigned_32) return String is
      use Interfaces;
   begin
      return
        Image (Interfaces.Unsigned_8 (Shift_Right (bin and 16#ff00_0000#, 24)))
        & Image
            (Interfaces.Unsigned_8 (Shift_Right (bin and 16#00ff_0000#, 16)))
        & Image
            (Interfaces.Unsigned_8 (Shift_Right (bin and 16#0000_ff00#, 8)))
        & Image (Interfaces.Unsigned_8 (bin and 16#0000_00ff#));
   end Image;

   -- codemd: begin segment=BlockHex caption=Block of memory to hex
   --  Reading raw bytes through an address overlay is outside SPARK: the
   --  overlaid object has no initialisation the tool can account for.
   function Image (binptr : System.Address; Length : Integer) return String
   with SPARK_Mode => Off
   is
      -- use Interfaces;
      img    : String (1 .. 2 * Length);
      bytes  : array (1 .. Length) of Interfaces.Unsigned_8;
      for bytes'Address use binptr;
      hexstr : String (1 .. 2);
   begin
      for binptr in 1 .. Length loop
         hexstr := Image (bytes (binptr));
         img (2 * (binptr - 1) + 1 .. 2 * (binptr - 1) + 2) := hexstr;
      end loop;
      return img;
   end Image;
   --codemd: end

end Hex;
