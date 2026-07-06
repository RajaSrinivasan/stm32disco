with stm32.Timers ;
with stm32.Device ;
package toolkit.timers is

    basic_1 : constant access stm32.timers.Timer := stm32.Device.Timer_6'access ; 
    basic_2 : constant access stm32.timers.Timer := stm32.Device.Timer_7'access ;

    type UserCallback is access 
      procedure ( timerno : Integer ) ;

    type cadence_type is (
      One_Hz ,
      One_Fourth_Hz
    ) ;
    
    procedure SetupBasic( tmr : access stm32.timers.Timer ; cb : UserCallback ;
                          cadence : cadence_type := One_Hz );
end toolkit.timers;
