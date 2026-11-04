with Ada; use Ada;
with Ada.Unchecked_Conversion ;
with toolkit.i2c ; use toolkit.i2c ;
with tsl2591x;

package body tsl2591x is

   function Gain_Value( g : Gain_Type ) return float is
   begin
      case g is
         when Low    => return 1.0;
         when Medium => return 25.0;
         when High   => return 428.0;
         when Max    => return 9876.0;
      end case;
   end Gain_Value;
   function Integration_Time( itt : Integration_Time_Type ) return float is
   begin
      case itt is
         when Ms_100 => return 100.0 ;
         when Ms_200 => return 200.0 ;
         when Ms_300 => return 300.0 ;
         when Ms_400 => return 400.0 ;
         when Ms_500 => return 500.0 ;
         when Ms_600 => return 600.0 ;
      end case ;
   end Integration_Time;

   procedure Initialize
     (This    : in out TSL2591X_LightSensor ;
      Address : hal.i2c.I2C_Address := Addr ;
      integ : Integration_Time_Type := Ms_200 ; 
      gain : Gain_Type := Medium ; 
      Status  : out HAL.I2C.I2C_Status) is
   begin
      toolkit.i2c.Attach ; 
      This.adr := Address ;
      Configure( This , integ , gain , status );
      if Status /= HAL.I2C.Ok then
         return;
      end if;
      Enable(This,Status);
   end Initialize;
      
   function To_UInt8 is new Ada.Unchecked_Conversion
   (Control_RegType, HAL.UInt8);

   procedure Configure( This    : in out TSL2591X_LightSensor ;
                        integ : Integration_Time_Type ; gain : Gain_Type ; 
                        Status  : out HAL.I2C.I2C_Status ) is
      pkt : HAL.I2C.I2C_Data (1 .. 1);
   begin
      This.ctrl.integ := integ ;
      This.integtime := tsl2591x.Integration_Time(integ) ;
      This.ctrl.gain := gain ;
      This.gain := Gain_Value( gain ) ;
      This.ctrl.reset := false ;
      pkt(1) := To_Uint8( This.ctrl );
      toolkit.i2c.Write (Status , This.adr , REG_CONTROL , pkt);
   end Configure;
                        
   procedure Enable
     (This    : in out TSL2591X_LightSensor ;
      stat : out hal.i2c.I2C_Status) is
     pkt : HAL.I2C.I2C_Data (1 .. 1);
   begin
      pkt (1) := hal.UInt8(REG_ENABLE_VAL) ;
      toolkit.i2c.Write (stat, This.adr , REG_ENABLE , pkt);
   end Enable ;

   function WhoRU (This    : in out TSL2591X_LightSensor ;
                   stat : out hal.i2c.I2C_Status) return Unsigned_8 is
      rawresult : hal.i2c.i2c_data (1 .. 1);
   begin
      toolkit.i2c.Read (stat, This.adr , REG_ID , rawresult);
      return Unsigned_8 (rawresult (1));
   end WhoRU;

   -- codemd: begin segment=readls caption="Read of raw values from tbe component" ;
   procedure Read
   (This : in out TSL2591X_LightSensor;
      stat : out HAL.I2C.I2C_Status;
      CH0, CH1 : out Unsigned_16)
   is
      raw : HAL.I2C.I2C_Data (1 .. 4) := (others => 0);
   begin
      CH0 := 0; CH1 := 0;
      toolkit.i2c.Read (stat, This.adr, REG_CH0, raw);  -- REG_CH0 = 16#A0# or 16#14#
      if stat /= HAL.I2C.Ok then
         return;
      end if;
      CH0 := Unsigned_16 (raw (1)) + Unsigned_16 (raw (2)) * 16#100# ;
      CH1 := Unsigned_16 (raw (3)) + Unsigned_16 (raw (4)) * 16#100# ;
   end Read;
   -- codemd: end

   -- codemd: begin segment=calclux caption="Calculate the illuminance"
   procedure Calculate_Lux
   (This : TSL2591X_LightSensor;
    CH0  : Unsigned_16;
    CH1  : Unsigned_16;
    value : out float ;
    irratio : out float ) is
    cpl : float := ( This.integtime * This.gain ) / Lux_Div ;
    ratio : float ;
   begin

      if CH0 = 0 or
         CH1 >= CH0
      then
         value := 0.0 ;
         irratio := 0.0 ;
         return ;
      end if ;

      Ratio := Float (CH1) / Float (CH0);
      irratio := ratio ;
      value :=
         ((Float (CH0 - CH1)) * (1.0 - Ratio))
         / cpl ;

   end Calculate_Lux;
   -- codemd: end
   
end tsl2591x;