with stm32.Timers ;
with stm32.Device ;
package toolkit.timers is
    basic_1 : constant access stm32.timers.Timer := stm32.Device.Timer_6'access ; 
    basic_2 : constant access stm32.timers.Timer := stm32.Device.Timer_7'access ;

    type UserCallback is access 
      procedure ( timerno : Integer ) ;

    procedure SetupBasic( tmr : access stm32.timers.Timer ; cb : UserCallback );
end toolkit.timers;
