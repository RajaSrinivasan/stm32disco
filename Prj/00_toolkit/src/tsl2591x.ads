-- CQRobot Color sensor - TSL2591X
with Interfaces ; use Interfaces ;
with STM32.I2C;
with HAL;     use HAL;
with HAL.I2C; use HAL.I2C;

with stm32.device; use stm32.device;

package tsl2591x is
      pragma SPARK_Mode (Off);
-- Interface to the LighSensor
-- https://www.amazon.com/CQRobot-Ambient-Compatible-Raspberry-TSL25911FN/dp/B083KM51DF/ref=ast_sto_dp_puis
   type TSL2591X_LightSensor is
     limited private ;

   Addr : constant hal.i2c.I2C_Address := 16#29# * 2 ;
   Id : constant := 16#50# ;

   REG_BASE : constant HAL.UInt16 := 16#a0# ;

   REG_ENABLE : constant  HAL.UInt16 := REG_BASE or 16#00# ;
   REG_CONTROL : constant  HAL.UInt16 := REG_BASE or 16#01# ;

   REG_CH0 : constant  HAL.UInt16 := REG_BASE or 16#14# ;
   REG_CH0_LOW : constant  HAL.UInt16 := REG_CH0 ;
   REG_CH0_HIGH : constant  HAL.UInt16 := REG_BASE or 16#15# ;
   REG_CH1 : constant  HAL.UInt16 := REG_BASE or 16#16# ;
   REG_CH1_LOW : constant  HAL.UInt16 := REG_CH1 ;
   REG_CH1_HIGH : constant  HAL.UInt16 := REG_BASE or 16#17# ;

   REG_ID : constant  HAL.UInt16 := REG_BASE or 16#12# ;
   REG_STATUS : constant HAL.UInt16 := REG_BASE or 16#13# ;


   REG_ID_Value    : constant HAL.UInt8 := 16#50#;

   REG_ENABLE_VAL : constant Unsigned_8 := 16#93# ;

   type Gain_Type is
      (Low, Medium, High, Max);
   function Gain_Value( g : Gain_Type ) return float ;

   type Integration_Time_Type is
      (Ms_100, Ms_200, Ms_300, Ms_400, Ms_500, Ms_600);
   function Integration_Time( itt : Integration_Time_Type ) return float ;
   
   type Control_RegType is
   record
      integ : Integration_Time_Type ;
      gain : Gain_Type ;
      reset : boolean ;
   end record ;
   for Control_RegType use
   record
      integ at 0 range 0..2 ;
      gain at 0 range 4..5 ;
      reset at 0 range 7..7 ;
   end record ;
   for Control_RegType'Size use 8 ;

   procedure Initialize
     (This    : in out TSL2591X_LightSensor ;
      Address : hal.i2c.I2C_Address := Addr ;
      integ : Integration_Time_Type := Ms_200 ; 
      gain : Gain_Type := Medium ; 
      Status  : out HAL.I2C.I2C_Status);

   procedure Configure( This    : in out TSL2591X_LightSensor ;
                        integ : Integration_Time_Type ; gain : Gain_Type ; 
                        Status  : out HAL.I2C.I2C_Status );

   procedure Enable
     (This    : in out TSL2591X_LightSensor ;
      stat : out hal.i2c.I2C_Status) ; 

   function WhoRU (This    : in out TSL2591X_LightSensor ;
                   stat : out hal.i2c.I2C_Status) return Unsigned_8;
   procedure Read
     (This    : in out TSL2591X_LightSensor ;
      stat : out hal.i2c.I2C_Status; 
      CH0 , CH1 : out Unsigned_16) ;

   Lux_Div : constant float := 408.0 ;

   -- Lux (lx) is the SI unit of illuminance:
   -- 1 lux = 1 lumen per square meter (lm/m²)

--  Typical real-world values:

--  Environment	         Approx. lux
--  Complete darkness	      0–1 lx
--  Moonlight	               0.1–1 lx
--  Dim room	               10–50 lx
--  Normal home lighting	   100–300 lx
--  Office lighting	         300–1,000 lx
--  Bright indoor lighting	   1,000–5,000 lx
--  Overcast daylight	      1,000–10,000 lx
--  Direct sunlight	         50,000–100,000+ lx

   procedure Calculate_Lux
   (This : TSL2591X_LightSensor;
    CH0  : Unsigned_16;
    CH1  : Unsigned_16 ;
    value : out float ;
    irratio : out float ) ;

private
      type TSL2591X_LightSensor  is
      record
         adr : hal.i2c.I2C_Address := Addr ;
         ctrl : Control_RegType ;
         gain : float ;
         integtime : float ;
      end record ;

end tsl2591x ;