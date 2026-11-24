with HAL;          use HAL;
with STM32.GPIO;   use STM32.GPIO;
with STM32.Device; use STM32.Device;
with stm32.board;  use stm32.board;
with toolkit.led;  use toolkit.led;
with STM32_SVD.I2C;

package body toolkit.i2c is
   pragma SPARK_Mode (Off);

   port : stm32.i2c.i2c_port renames stm32.Device.i2c_3;
   attached : Boolean := False;

   procedure Init_I2C3_GPIO is
   begin
      -- PA8 = I2C3_SCL
      Configure_IO
        (PA8,
         (Mode           => Mode_AF,
          Resistors      => Pull_Up,
          AF_Output_Type => Open_Drain,
          AF_Speed       => Speed_50MHz,
          AF             => GPIO_AF_I2C3_4));

      -- PC9 = I2C3_SDA
      Configure_IO
        (PC9,
         (Mode           => Mode_AF,
          Resistors      => Pull_Up,
          AF_Output_Type => Open_Drain,
          AF_Speed       => Speed_50MHz,
          AF             => GPIO_AF_I2C3_4));
   end Init_I2C3_GPIO;

   -- codemd: begin segment=i2cattach caption="Attach and Initialize I2C3"
   procedure Attach is
      cfg : stm32.i2c.I2C_Configuration;
   begin
      if attached then
         return;
      end if;
      pragma Debug (stm32.GPIO.Set (stm32.board.Blue_LED));
      Enable_Clock (GPIO_A);
      Enable_Clock (GPIO_C);
      Enable_Clock (I2C_3);
      Init_I2c3_GPIO;
      cfg.Clock_Speed := 100_000;
      cfg.Mode := stm32.i2c.I2C_Mode;
      cfg.Addressing_Mode := stm32.i2c.Addressing_Mode_7bit;
      cfg.Own_Address := 0;
      stm32.i2c.Configure (stm32.Device.i2c_3, cfg);
      stm32.i2c.Set_State (stm32.Device.i2c_3, true);
      attached := True;
   end Attach;
   -- codemd: end

   -- codemd: begin segment=i2cread caption="Read a register (memory) from device"
   procedure Read
     (stat   : out hal.i2c.I2C_Status;
      addr   : hal.i2c.I2C_Address;
      reg    : hal.UInt16;
      result : in out hal.i2c.i2c_data)
   is
      Status : hal.i2c.i2c_status;
   begin
      stm32.i2c.Mem_Read
        (This          => port,
         Addr          => addr,
         Mem_Addr      => Reg,
         Mem_Addr_Size => HAL.I2C.Memory_Size_8b,
         Data          => result,
         Status        => status);
      stat := Status;
   end Read;
   -- codemd: end

   -- codemd: begin segment=i2cwrite caption="Write to a register (memory) on the device device"
   procedure Write
     (stat : out hal.i2c.I2C_Status;
      addr : hal.i2c.I2C_Address;
      reg  : hal.UInt16;
      data : in out hal.i2c.i2c_data) is
   begin
      stm32.i2c.Mem_Write
        (port,
         addr,
         Mem_Addr      => reg,
         Mem_Addr_Size => HAL.I2C.Memory_Size_8b,
         Data          => data,
         Status        => Stat);
   end Write;
   -- codemd: end

   -- codemd: begin segment=i2cprobe caption="Probe for a device at an address"
   procedure Probe
     (stat    : out hal.i2c.I2C_Status;
      addr    : hal.i2c.I2C_Address;
      timeout : Natural := 5)
   is
      --  A one byte read: the device has to ACK its address before any
      --  data moves. Reading is used rather than writing so that no device
      --  ever sees a stray register pointer or command byte.
      scratch : hal.i2c.I2C_Data (1 .. 1);
   begin
      stm32.i2c.Master_Receive
        (This    => port,
         Addr    => addr,
         Data    => scratch,
         Status  => stat,
         Timeout => timeout);
      --  On a NACK the driver has already generated STOP and cleared the
      --  acknowledge failure flag. A timeout is abandoned without a STOP,
      --  so release the bus here before anything else uses it.
      if stat = hal.i2c.Err_Timeout then
         STM32_SVD.I2C.I2C3_Periph.CR1.STOP := True;
      end if;
   end Probe;
   -- codemd: end

   -- codemd: begin segment=i2cenum caption="Enumerate the devices on the network"
   procedure Enumerate
     (stat  : out hal.i2c.I2C_Status;
      found : out Device_Map;
      count : out Natural)
   is
      probestat : hal.i2c.I2C_Status;
   begin
      found := (others => False);
      count := 0;
      stat := hal.i2c.Ok;
      Attach;
      for a in First_Address .. Last_Address loop
         Probe (probestat, hal.i2c.I2C_Address (a) * 2);
         case probestat is
            when hal.i2c.Ok =>
               found (a) := True;
               count := count + 1;
            when hal.i2c.Err_Error =>
               null;   --  NACK: nothing at this address
            when hal.i2c.Err_Timeout | hal.i2c.Busy =>
               stat := probestat;   --  bus is stuck. no point continuing
               return;
         end case;
      end loop;
   end Enumerate;
   -- codemd: end

end toolkit.i2c;
