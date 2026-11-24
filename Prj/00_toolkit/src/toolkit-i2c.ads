with hal.i2c;
with stm32.Device; use stm32.Device;
with stm32.i2c;    use stm32.i2c;
with hal.i2c;      use hal.i2c;

package toolkit.i2c is
   pragma SPARK_Mode (Off);
   procedure Attach;
   procedure Read
     (stat   : out hal.i2c.I2C_Status;
      addr   : hal.i2c.I2C_Address;
      reg    : hal.UInt16;
      result : in out hal.i2c.i2c_data);
   procedure Write
     (stat : out hal.i2c.I2C_Status;
      addr : hal.i2c.I2C_Address;
      reg  : hal.UInt16;
      data : in out hal.i2c.i2c_data);

   -- codemd: begin segment=i2cenumspec caption="Enumerate devices on the I2C network"
   --  Valid 7 bit device addresses. 16#00#..16#07# and 16#78#..16#7F# are
   --  reserved by the I2C specification and are never probed.
   First_Address : constant hal.UInt7 := 16#08#;
   Last_Address  : constant hal.UInt7 := 16#77#;

   --  One entry per 7 bit address; True when a device acknowledged
   type Device_Map is array (hal.UInt7) of Boolean;

   --  Probe a single device. addr uses the same (7 bit address * 2)
   --  convention as Read and Write. stat is Ok when the device ACKs,
   --  Err_Error when nobody answers (NACK) and Err_Timeout / Busy when
   --  the bus itself is not responding.
   procedure Probe
     (stat    : out hal.i2c.I2C_Status;
      addr    : hal.i2c.I2C_Address;
      timeout : Natural := 5);

   --  Probe First_Address .. Last_Address. found (a) is True for every
   --  7 bit address a that acknowledged and count is the number found.
   --  stat is Ok when the scan completed; Err_Timeout or Busy when the
   --  scan was abandoned because the bus stopped responding.
   procedure Enumerate
     (stat  : out hal.i2c.I2C_Status;
      found : out Device_Map;
      count : out Natural);
   -- codemd: end
end toolkit.i2c;
