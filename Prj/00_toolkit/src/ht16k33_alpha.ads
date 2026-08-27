--  HT16K33_Alpha
--
--  Ada port of SparkFun's SparkFun_Alphanumeric_Display_Arduino_Library
--  (HT16K33/VK16K33 driving a 4-digit, 14-segment Qwiic Alphanumeric
--  Display) for use with Ada_Drivers_Library on STM32F4.
--
--  Structurally mirrors the Arduino library: 16-byte-per-display RAM
--  buffer (the chip has 8 RAM words even though only 4 are used by
--  this display), 14 named segment bits (SEG_A .. SEG_N), and the
--  same three command classes (system setup / display setup /
--  dimming setup).

with STM32.I2C;
with HAL; use HAL;
with HAL.I2C; use HAL.I2C;

with stm32.device ; use stm32.device;
package HT16K33_Alpha is

   type HT16K33_Display (Port : not null access STM32.I2C.I2C_Port'Class) is
     limited private;

   -- Default_Address : constant STM32.I2C.I2C_Address := 16#70# * 2;
   Default_Address : constant hal.i2c.I2C_Address := 16#70# * 2;


Seg_A  : constant UInt16 := 16#0001#;
Seg_B  : constant UInt16 := 16#0002#;
Seg_C  : constant UInt16 := 16#0004#;
Seg_D  : constant UInt16 := 16#0008#;
Seg_E  : constant UInt16 := 16#0010#;
Seg_F  : constant UInt16 := 16#0020#;

Seg_G1 : constant UInt16 := 16#0040#;
Seg_G2 : constant UInt16 := 16#0080#;
Seg_H  : constant UInt16 := 16#0100#;

Seg_J  : constant UInt16 := 16#0200#;
Seg_K  : constant UInt16 := 16#0400#;
Seg_L  : constant UInt16 := 16#0800#;
Seg_M  : constant UInt16 := 16#1000#;
Seg_N  : constant UInt16 := 16#2000#;

Seg_DP : constant UInt16 := 16#4000#;

   function Is_Connected
     (This    : in out HT16K33_Display;
      Address : hal.i2c.I2C_Address := Default_Address) return Boolean;
   --  Mirrors the Arduino library's begin()/isConnected() ACK check --
   --  call this BEFORE Initialize and bail out if it returns False,
   --  the way the reference examples do ("Device did not
   --  acknowledge! Freezing.") rather than proceeding blind.

   procedure Initialize
     (This    : in out HT16K33_Display;
      Address : hal.i2c.I2C_Address := Default_Address ;
      Status : out HAL.I2C.I2C_Status );

   procedure Set_Brightness (This : in out HT16K33_Display; Duty : UInt4);
   --  0 .. 15. Note: per the library's release notes, 0 still yields
   --  ~1/16 brightness, not fully off.

   procedure Clear (This : in out HT16K33_Display);

   procedure Illuminate_Char
     (This   : in out HT16K33_Display;
      Digit  : Natural ; 
      Ch     : Character);


   procedure Write_String (This : in out HT16K33_Display; S : String);

   procedure Update_Display (This : in out HT16K33_Display);
   --  Pushes the FULL 16-byte display RAM (all 8 words), matching
   --  the reference library's updateDisplay(), rather than only the
   --  8 bytes strictly needed for 4 digits.


   procedure Put_Line( Status : out hal.i2c.i2c_status ; str : String );
private

   --  8 words (16 bytes) of RAM, matching the physical HT16K33/
   --  VK16K33 RAM layout, even though this 4-digit display only
   --  drives the first 4 words.
   type Display_RAM is array (0 .. 15) of UInt8;
   type HT16K33_Display (Port : not null access STM32.I2C.I2C_Port'Class) is
   limited record
      Addr : hal.i2c.I2C_Address:= Default_Address;
      RAM  : Display_RAM := (others => 0);
   end record;
   disp : aliased HT16K33_Display (stm32.device.i2c_3'access) ;
   protected type Display( device : access HT16K33_Display) is
      procedure Put_Line( status : out HAL.I2C.I2C_Status ; str : String );
   private
      initialized : boolean := false ;
   end Display ;

   mydisplay : Display( disp'access ) ;
end HT16K33_Alpha;
