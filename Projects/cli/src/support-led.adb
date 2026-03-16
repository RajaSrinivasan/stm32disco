
with STM32.Board ; 
with STM32.GPIO ;

with Morsecode ;
with support.led;
with terminal ;

package body support.led is

   use STM32.board ; -- , stm32.gpio;

   task body LED_Blinker is
      myspec     : spec_ptr_type ;
   begin

      loop
         LED_Bank.Get (id , myspec );
         if myspec /= null then
            if myspec.pattern in 'A' .. 'Z' then
               Morsecode.Generate (myspec.pattern, myspec.led) ;
            else
               Toggle( myspec.led ) ;
               delay myspec.offtime ;
            end if ;
         end if ;
         delay 5.0 ;
      end loop;

   end LED_Blinker;

   protected body LED_Bank is
      entry Register ( spec : spec_ptr_type ) 
         when next_id <= MAX_LEDS is
      begin         
         spec_array (spec.id) := spec ;
         next_id := next_id + 1 ;         
      end Register;

      entry Set( id : in Integer ; pattern : in Character ) when next_id > 0 is
      begin
         if id > 0 and then id <= MAX_LEDS then
            spec_array (id).pattern := pattern ;
         end if ;
      end Set;

      entry Get( id : in Integer ; spec : out spec_ptr_type ) when next_id > 0 is
      begin
         if id > 0 and then id < MAX_LEDS then
            spec := spec_array (id) ;
         else
            spec := null ;
         end if ;
      end Get;
   end LED_Bank;

   procedure Initialize( dev : in out STM32.Board.User_LED) is
   begin
      Enable_Clock (dev) ;
      stm32.GPIO.Configure_IO
        (dev,
         (stm32.gpio.Mode_Out,
          Resistors   => stm32.gpio.Floating,
          Output_Type => stm32.gpio.Push_Pull,
          Speed       => stm32.gpio.Speed_100MHz));

      stm32.GPIO.Clear(dev) ;
   end Initialize;

   procedure Toggle( dev : in out STM32.Board.User_LED) is
   begin
      stm32.GPIO.Toggle(dev) ;
   end Toggle;

begin

   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;

   Initialize( status_led ) ;

end support.led ;