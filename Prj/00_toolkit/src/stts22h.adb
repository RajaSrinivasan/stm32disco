with hal ; use hal ;
with hal.i2c ; use hal.i2c ;
with stm32.device ; use stm32.device ;
with toolkit.i2c ;

package body stts22h is

   function Threshold( t : Temperature_Type ) return Unsigned_8 is
   begin
      return Unsigned_8(Integer((t / ThreshMult)) + ThreshOffset) ;
   end Threshold;

   function Threshold( reg : Unsigned_8 ) return Temperature_Type is
   begin
      return ThreshMult * Temperature_Type( reg - ThreshOffset );
   end Threshold;

   function Temperature( L,H : Unsigned_8 ) return Temperature_Type is
      valfull: aliased Unsigned_16 := Shift_Left(Unsigned_16(H),8) + Unsigned_16(L) ;
      valint : Short_Integer ;
      for valint'Address use valfull'Address ;
   begin
      return Temperature_Type( valint ) / Temp_Mult ;
   end Temperature;
   function WhoRU ( stat : out hal.i2c.I2C_Status ) return Unsigned_8 is
      rawresult : hal.i2c.i2c_data( 1..1) ;
      status : hal.i2c.i2c_Status ;
      result : Unsigned_8 ;
   begin
      stm32.i2c.Mem_Read
         (This => stm32.device.I2C_3 ,
          Addr => addr ,                       -- HAL.I2C.I2C_Address;
          Mem_Addr => UInt16(REG_WHOAMI) ,
          Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
          Data => rawresult ,
          Status => status );
      stat := Status ;
      return Unsigned_8( rawresult(1) );
   end WhoRU ;
   function Ctrl ( stat : out hal.i2c.I2C_Status ) return Unsigned_8 is
      rawresult : hal.i2c.i2c_data( 1..1) ;
      status : hal.i2c.i2c_Status ;
      result : Unsigned_8 ;
   begin
      stm32.i2c.Mem_Read
         (This => stm32.device.I2C_3 ,
          Addr => addr ,                       -- HAL.I2C.I2C_Address;
          Mem_Addr => UInt16(REG_CTRL) ,
          Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
          Data => rawresult ,
          Status => status );
      stat := Status ;
      return Unsigned_8( rawresult(1) );
   end Ctrl ;
   function Read ( stat : out hal.i2c.I2C_Status ) return Temperature_Type is
      rawresult : hal.i2c.i2c_data( 1.. 2) ;
      status : hal.i2c.i2c_Status ;
      result : Temperature_Type ;
   begin
     stm32.i2c.Mem_Read
     (This => stm32.device.I2C_3 ,
      Addr => addr ,                       -- HAL.I2C.I2C_Address;
      Mem_Addr => UInt16(REG_TEMP_L_OUT) ,
      Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
      Data => rawresult ,
      Status => status );
      stat := Status ;
      result := Temperature( Unsigned_8(rawresult(1)) , Unsigned_8(rawresult(2)) );
      return result ;
   end Read ;
   function Read ( stat : out hal.i2c.I2C_Status ;
                   low, high : out Unsigned_8 ) return Temperature_Type is
      rawresult : hal.i2c.i2c_data( 1.. 2) ;
      status : hal.i2c.i2c_Status ;
      result : Temperature_Type ;
   begin
     stm32.i2c.Mem_Read
     (This => stm32.device.I2C_3 ,
      Addr => addr ,                       -- HAL.I2C.I2C_Address;
      Mem_Addr => UInt16(REG_TEMP_L_OUT) ,
      Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
      Data => rawresult ,
      Status => status );
      stat := Status ;
      low := Unsigned_8(rawresult(1));
      high := Unsigned_8(rawresult(2)) ;
      result := Temperature( Unsigned_8(rawresult(1)) , Unsigned_8(rawresult(2)) );
      return result ;
   end Read ;

   procedure Setup ( stat : out hal.I2C.I2c_Status ) is
      CTRLVAL : constant :=   SETGET_CTRL_FREERUN +
                              SETGET_CTRL_IF_ADD_INC +
                              SETGET_CTRL_AVG0 +
                              SETGET_CTRL_AVG1 ;
      pkt : HAL.I2C.I2C_Data( 1 .. 1 );
      status : hal.i2c.i2c_Status ;
   begin
      pkt(1) := CTRLVAL ;
      stm32.i2c.Mem_Write( stm32.device.I2C_3 , addr , 
                  Mem_Addr => UInt16(REG_CTRL) ,
                  Mem_Addr_Size => HAL.I2C.Memory_Size_8b ,
                  Data => pkt ,
                  Status => Status );

   end Setup ;

begin
   toolkit.i2c.Attach ;
end stts22h ;