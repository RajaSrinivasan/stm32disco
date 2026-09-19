with HAL.I2C; use HAL.I2C;

package body HT16K33_Alpha is
   pragma SPARK_Mode (Off);

   System_Setup_Cmd  : constant UInt8 := 16#20#;
   Display_Setup_Cmd : constant UInt8 := 16#80#;
   Dimming_Setup_Cmd : constant UInt8 := 16#E0#;

   Oscillator_On_Bit : constant UInt8 := 1;
   Display_On_Bit    : constant UInt8 := 1;
   -- Blink bits sit at bit 1-2 of the display-setup command; 0 = no blink.

   -- codemd: begin segment=charpatt caption="Character to illumination pattern"
   function Segment_Pattern (Ch : Character) return UInt16 is
   begin
      case Ch is
         when '0' =>
            return 2#00000000111111#; --, // '0'

         when '1' =>
            return 2#00010000000110#; -- , // '1'

         when '2' =>
            return 2#00000101011011#; -- , // '2'

         when '3' =>
            return 2#00000101001111#; --, // '3'

         when '4' =>
            return 2#00000101100110#; --, // '4'

         when '5' =>
            return 2#00000101101101#; --, // '5'

         when '6' =>
            return 2#00000101111101#; --, // '6'

         when '7' =>
            return 2#01010000000001#; --, // '7'

         when '8' =>
            return 2#00000101111111#; --, // '8'

         when '9' =>
            return 2#00000101100111#; --, // '9'

            --codemd: end

         when 'A' =>
            return 2#00000101110111#; -- WHEN 'A'

         when 'B' =>
            return 2#01001100001111#; -- WHEN 'B'

         when 'C' =>
            return 2#00000000111001#; -- WHEN 'C'

         when 'D' =>
            return 2#01001000001111#; -- WHEN 'D'

         when 'E' =>
            return 2#00000101111001#; -- WHEN 'E'

         when 'F' =>
            return 2#00000101110001#; -- WHEN 'F'

         when 'G' =>
            return 2#00000100111101#; -- WHEN 'G'

         when 'H' =>
            return 2#00000101110110#; -- WHEN 'H'

         when 'I' =>
            return 2#01001000001001#; -- WHEN 'I'

         when 'J' =>
            return 2#00000000011110#; -- WHEN 'J'

         when 'K' =>
            return 2#00110001110000#; -- WHEN 'K'

         when 'L' =>
            return 2#00000000111000#; -- WHEN 'L'

         when 'M' =>
            return 2#00010010110110#; -- WHEN 'M'

         when 'N' =>
            return 2#00100010110110#; -- WHEN 'N'

         when 'O' =>
            return 2#00000000111111#; -- WHEN 'O'

         when 'P' =>
            return 2#00000101110011#; -- WHEN 'P'

         when 'Q' =>
            return 2#00100000111111#; -- WHEN 'Q'

         when 'R' =>
            return 2#00100101110011#; -- WHEN 'R'

         when 'S' =>
            return 2#00000110001101#; -- WHEN 'S'

         when 'T' =>
            return 2#01001000000001#; -- WHEN 'T'

         when 'U' =>
            return 2#00000000111110#; -- WHEN 'U'

         when 'V' =>
            return 2#10010000110000#; -- WHEN 'V'

         when 'W' =>
            return 2#10100000110110#; -- WHEN 'W'

         when 'X' =>
            return 2#10110010000000#; -- WHEN 'X'

         when 'Y' =>
            return 2#01010010000000#; -- WHEN 'Y'

         when 'Z' =>
            return 2#10010000001001#; -- WHEN 'Z'

         when ' ' =>
            return 2#00000000000000#; -- ' ' (space)

         when '!' =>
            return 2#00001000001000#; -- '!'

         when '"' =>
            return 2#00001000000010#; -- '"'

         when '#' =>
            return 2#01001101001110#; -- '#'

         when '$' =>
            return 2#01001101101101#; -- '$'

         when '%' =>
            return 2#10010000100100#; -- '%'

         when '&' =>
            return 2#00110011011001#; -- '&'

         when '(' =>
            return 2#00000000111001#; -- '('

         when ')' =>
            return 2#00000000001111#; -- ')'

         when '*' =>
            return 2#11111010000000#; -- '*'

         when '+' =>
            return 2#01001101000000#; -- '+'

         when ',' =>
            return 2#10000000000000#; -- ','

         when '.' =>
            return 2#00000000000000#; -- '.'

         when '/' =>
            return 2#10010000000000#; -- '/'

         when ':' =>
            return 2#00000000000000#; -- ':'

         when ';' =>
            return 2#10001000000000#; -- ';'

         when '<' =>
            return 2#00110000000000#; -- '<'

         when '=' =>
            return 2#00000101001000#; -- '='

         when '>' =>
            return 2#01000010000000#; -- '>'

         when '?' =>
            return 2#01000100000011#; -- '?'

         when '@' =>
            return 2#00001100111011#; -- '@'
            -- Symbols

         when '-' =>
            return 16#0140#;

         when others =>
            return 16#3FFF#;  -- SparkFun "unknown character"
      end case;
   end Segment_Pattern;


   ------------------
   -- Is_Connected --
   ------------------

   function Is_Connected
     (This    : in out HT16K33_Display;
      Address : hal.i2c.I2C_Address := Default_Address) return Boolean
   is
      Status : I2C_Status;
   begin
      This.Addr := Address;
      --  Zero-effect probe: re-send the oscillator-on command and
      --  just check whether it's ACKed, mirroring isConnected().
      This.Port.Master_Transmit
        (Addr   => This.Addr,
         Data   => (0 => System_Setup_Cmd or Oscillator_On_Bit),
         Status => Status);
      return Status = HAL.I2C.Ok;
   end Is_Connected;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize
     (This    : in out HT16K33_Display;
      Address : hal.i2c.I2C_Address := Default_Address;
      Status  : out I2c_Status) is

   begin
      This.Addr := Address;

      This.Port.Master_Transmit
        (Addr   => This.Addr,
         Data   => (0 => System_Setup_Cmd or Oscillator_On_Bit),
         Status => Status);

      This.Port.Master_Transmit
        (Addr   => This.Addr,
         Data   => (0 => Display_Setup_Cmd or Display_On_Bit),
         Status => Status);

      Set_Brightness (This, 15);
      Clear (This);
      Update_Display (This);
   end Initialize;

   --------------------
   -- Set_Brightness --
   --------------------

   procedure Set_Brightness (This : in out HT16K33_Display; Duty : UInt4) is
      Status : I2C_Status;
   begin
      This.Port.Master_Transmit
        (Addr   => This.Addr,
         Data   => (0 => Dimming_Setup_Cmd or UInt8 (Duty)),
         Status => Status);
   end Set_Brightness;

   -----------
   -- Clear --
   -----------

   procedure Clear (This : in out HT16K33_Display) is
   begin
      This.RAM := (others => 0);
   end Clear;

   ---------------------
   -- Illuminate_Char --
   ---------------------
   procedure Illuminate_Char
     (This : in out HT16K33_Display; Digit : Natural; Ch : Character)
   is
      Pattern : constant UInt16 := Segment_Pattern (Ch);

      Com    : Natural;
      Row    : Natural;
      Offset : Natural;
      Adr    : Natural;
      Dat    : UInt8;
   begin
      for I in 0 .. 13 loop

         if (Pattern and Shift_Left (UInt16 (1), I)) /= 0 then

            -- Equivalent to SparkFun: 'A' + I
            declare
               Segment : constant Character :=
                 Character'Val (Character'Pos ('A') + I);
            begin

               Com := Character'Pos (Segment) - Character'Pos ('A');

               if Com > 6 then
                  Com := Com - 7;
               end if;

               -- SparkFun special cases
               if Segment = 'I' then
                  Com := 0;
               elsif Segment = 'H' then
                  Com := 1;
               end if;

               Row := Digit mod 4;

               if Segment > 'G' then
                  Row := Row + 4;
               end if;

               Offset := (Digit / 4) * 16;

               Adr := Com * 2 + Offset;

               if Row > 7 then
                  Adr := Adr + 1;
                  Row := Row - 8;
               end if;

               Dat := Shift_Left (UInt8 (1), Row);

               This.RAM (Adr) := This.RAM (Adr) or Dat;

            end;
         end if;

      end loop;
   end Illuminate_Char;

   --codemd: begin segment=dispwrite caption="Write a string to the display"
   procedure Write_String (This : in out HT16K33_Display; S : String) is
   begin
      for D in 0 .. 3 loop
         This.RAM (D * 2) := 0;
         This.RAM (D * 2 + 1) := 0;
      end loop;

      for I in S'Range loop
         exit when I - S'First > 3;
         Illuminate_Char (This, I - S'First, S (I));
      end loop;
   end Write_String;
   --codemd: end

   -- codemd: begin caption=dispupdate caption="Transmit the buffer to tbe device"
   procedure Update_Display (This : in out HT16K33_Display) is
      Status  : I2C_Status;
      Payload : I2C_Data (0 .. 16);
   begin
      Payload (0) := 16#00#;  --  RAM start address
      for I in This.RAM'Range loop
         Payload (1 + I) := This.RAM (I);
      end loop;
      This.Port.Master_Transmit
        (Addr => This.Addr, Data => Payload, Status => Status);
   end Update_Display;
   -- codemd: end

   protected body Display is
      procedure Put_Line (Status : out HAL.I2C.I2C_Status; str : String) is
      begin
         if not initialized then
            Initialize (Device.all, Status => Status);
            if Status = HAL.I2C.Ok then
               initialized := true;
            else
               return;
            end if;
         end if;
         Status := HAL.I2C.Ok;
         Clear (device.all);
         Write_String (device.all, str);
         Update_Display (device.all);
      end Put_Line;
   end Display;
   procedure Put_Line (Status : out hal.i2c.i2c_status; str : String) is
   begin
      mydisplay.Put_Line (Status, str);
   end Put_Line;
end HT16K33_Alpha;
