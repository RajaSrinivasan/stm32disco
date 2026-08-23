with hal.i2c;
with stm32.Device ; use stm32.Device ;
with stm32.i2c ; use stm32.i2c ;
with hal.i2c ; use hal.i2c ;

package toolkit.i2c is
   procedure Attach ;
   procedure Read ( stat : out hal.i2c.I2C_Status ;
                    addr : hal.i2c.I2C_Address ; 
                    reg : hal.UInt16 ;
                    result : in out hal.i2c.i2c_data ) ;
   procedure Write ( stat : out hal.i2c.I2C_Status ;
                    addr : hal.i2c.I2C_Address ; 
                    reg : hal.UInt16 ;
                    data : in out hal.i2c.i2c_data ) ;
end toolkit.i2c ;