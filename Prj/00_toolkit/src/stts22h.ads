with hal.i2c;
with Interfaces ; use Interfaces ;

with stm32.i2c ; use stm32.i2c ;
with hal.i2c ; use hal.i2c ;

package stts22h is

    addr : constant := 16#78# ;   

    -- Registers
   REG_WHOAMI : constant HAL.UInt16 := 16#01# ;
   REG_TEMP_H_LIMIT : constant HAL.UInt16 := 16#02# ;
   REG_TEMP_L_LIMIT : constant HAL.UInt16 := 16#03# ;
   REG_CTRL : constant HAL.UInt16 := 16#04# ;
   REG_STATUS : constant HAL.UInt16 := 16#05# ;
   REG_TEMP_L_OUT : constant HAL.UInt16 := 16#06# ;
   REG_TEMP_H_OUT : constant HAL.UInt16 := 16#07# ;

   RESP_WHOAMI : constant := 16#a0# ;

   RESP_STATUS_UNDER_THL : constant := 2#0000_0100# ;
   RESP_STATUS_OVER_THH : constant := 2#0000_0010# ;
   RESP_STATUS_BUSY : constant := 2#0000_0001# ;

   SETGET_CTRL_ONE_SHOT : constant := 2#0000_0001# ;
   SETGET_CTRL_TIME_OUT_DIS : constant := 2#0000_0010# ;
   SETGET_CTRL_FREERUN : constant := 2#0000_0100# ;
   SETGET_CTRL_IF_ADD_INC : constant := 2#0000_1000# ;
   SETGET_CTRL_AVG0 : constant := 2#0001_0000# ;
   SETGET_CTRL_AVG1 : constant := 2#0010_0000# ;
   SETGET_CTRL_BDU : constant := 2#0100_0000# ;
   SETGET_CTRL_LOW_ODR_START : constant := 2#1000_0000# ;
   SETGET_RESET : constant := 16#00# ;

   type Temperature_Type is delta 0.01 digits 6;

   ThreshMult : constant Temperature_Type := 0.64 ;
   ThreshOffset : constant := 64 ;
   function Threshold( t : Temperature_Type ) return Unsigned_8 ;
   function Threshold( reg : Unsigned_8 ) return Temperature_Type ;

   DISABLE_THRESHOLD_INTERRUPTS : constant Unsigned_8 := 16#00# ;

   Temp_Mult : constant Temperature_Type := 100.0 ;
   function Temperature( L,H : Unsigned_8 ) return Temperature_Type ;

   function WhoRU ( stat : out hal.i2c.I2C_Status ) return Unsigned_8 ;
   function Ctrl( stat : out hal.i2c.I2C_Status ) return Unsigned_8 ;

   function Read ( stat : out hal.i2c.I2C_Status ) return Temperature_Type ;
   function Read ( stat : out hal.i2c.I2C_Status ;
                   low, high : out Unsigned_8 ) return Temperature_Type ;
   procedure Setup ( stat : out hal.I2C.I2c_Status );
end stts22h;
