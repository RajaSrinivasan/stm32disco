with hal;          use hal;
with hal.i2c;      use hal.i2c;
with stm32.device; use stm32.device;
with toolkit.i2c;

package body stts22h is
   pragma SPARK_Mode (Off);

   function Threshold (t : Temperature_Type) return Unsigned_8 is
   begin
      return Unsigned_8 (Integer ((t / ThreshMult)) + ThreshOffset);
   end Threshold;

   function Threshold (reg : Unsigned_8) return Temperature_Type is
   begin
      return ThreshMult * Temperature_Type (reg - ThreshOffset);
   end Threshold;

   -- codemd: begin segment=tempcomp caption="Temperature Compute from raw values"
   function Temperature (L, H : Unsigned_8) return Temperature_Type is
      valfull : aliased Unsigned_16 :=
        Shift_Left (Unsigned_16 (H), 8) + Unsigned_16 (L);
      valint  : Short_Integer;
      for valint'Address use valfull'Address;
   begin
      return Temperature_Type (valint) / Temp_Mult;
   end Temperature;
   -- codemd: end

   function WhoRU (stat : out hal.i2c.I2C_Status) return Unsigned_8 is
      rawresult : hal.i2c.i2c_data (1 .. 1);
   begin
      toolkit.i2c.Read (stat, Addr, REG_WHOAMI, rawresult);
      return Unsigned_8 (rawresult (1));
   end WhoRU;

   function Ctrl (stat : out hal.i2c.I2C_Status) return Unsigned_8 is
      rawresult : hal.i2c.i2c_data (1 .. 1);
   begin
      toolkit.i2c.Read (stat, Addr, REG_CTRL, rawresult);
      return Unsigned_8 (rawresult (1));
   end Ctrl;

   -- codemd: begin segment=tempread caption="Temperature sensor configuration"
   function Read (stat : out hal.i2c.I2C_Status) return Temperature_Type is
      rawresult : hal.i2c.i2c_data (1 .. 2);
      result    : Temperature_Type;
   begin
      toolkit.i2c.Read (stat, Addr, REG_TEMP_L_OUT, rawresult);
      result :=
        Temperature (Unsigned_8 (rawresult (1)), Unsigned_8 (rawresult (2)));
      return result;
   end Read;
   -- codemd: end

   function Read
     (stat : out hal.i2c.I2C_Status; low, high : out Unsigned_8)
      return Temperature_Type
   is
      rawresult : hal.i2c.i2c_data (1 .. 2);
      result    : Temperature_Type;
   begin
      toolkit.i2c.Read (stat, Addr, REG_TEMP_L_OUT, rawresult);
      low := Unsigned_8 (rawresult (1));
      high := Unsigned_8 (rawresult (2));
      result :=
        Temperature (Unsigned_8 (rawresult (1)), Unsigned_8 (rawresult (2)));
      return result;
   end Read;

   -- codemd: begin segment=tempsetup caption="Temperature sensor configuration"
   procedure Setup (stat : out hal.I2C.I2c_Status) is
      CTRLVAL : constant :=
        SETGET_CTRL_FREERUN + SETGET_CTRL_IF_ADD_INC + SETGET_CTRL_AVG0
        + SETGET_CTRL_AVG1;
      pkt : HAL.I2C.I2C_Data (1 .. 1);
   begin
      pkt (1) := CTRLVAL;
      toolkit.i2c.Write (stat, addr, REG_CTRL, pkt);
   end Setup;
   -- codemd: end

begin
   toolkit.i2c.Attach;
end stts22h;
