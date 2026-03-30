
with STM32.GPIO ;

package body support.led is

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

   protected body LED_Parameters is
      procedure Set_Pattern ( id : Integer ; pattern : Character ; ON_Period : duration ) is
      begin
         if id >= 1 and then id <= MAX_LEDS then
            if pattern in 'A'..'Z' or pattern in '0'..'9' then
               params(id).pattern := pattern ;
            else  
               params(id).pattern := ASCII.NUL ;
            end if ;            
            params(id).ON_Period := ON_Period ;
         end if ;
      end Set_Pattern ;
      procedure Clear_Pattern ( id : Integer ) is
      begin
         if id >= 1 and then id <= MAX_LEDS then
            params(id).pattern := ASCII.NUL ;
            params(id).ON_Period := 1.0 ;
         end if ;
      end Clear_Pattern ;      
      procedure Get_Pattern ( id : Integer ; pattern : out Character ; ON_Period : out duration ) is
      begin
         if id in params'Range then
            pattern := params(id).pattern ;
            ON_Period := params(id).ON_Period ;
         else
            pattern := ASCII.NUL ;
            ON_Period := 1.0 ;
         end if ;
      end Get_Pattern ;
   end LED_Parameters;

   DELAY_TIME : constant duration := 5.0 ; -- Time to wait when no pattern is set
  
   task body LED_Blinker is
      myled     : GPIO_Point;

      p : Character ;
      O : duration ;
   begin
      myled := spec.led;
      loop
         LED_Parameters.Get_Pattern ( spec.id , p , O ) ;
         IF P in 'A'..'Z' or P in '0'..'9' then
            stm32.gpio.Set (myled) ;
            delay O ;
            stm32.gpio.Clear (myled) ;
            delay O ;
         else
            stm32.gpio.Clear (myled) ;
            delay DELAY_TIME ;
         end if ;
      end loop;
   end LED_Blinker;

   green      : spec_ptr_type :=
     new spec_type'(led => Green_LED, id => green_led_id );
   green_task :  LED_Blinker (green);

   red      : spec_ptr_type :=
     new spec_type'(led => Red_LED, id => red_led_id );
   red_task :  LED_Blinker (red);

   blue      : spec_ptr_type :=
     new spec_type'(led => Blue_LED, id => blue_led_id );
   blue_task :  LED_Blinker (blue);

   Orange      : spec_ptr_type :=
     new spec_type'(led => Orange_LED, id => orange_led_id );
   orange_task :  LED_Blinker (orange);

   Status      : spec_ptr_type :=
     new spec_type'(led => status_led, id => status_led_id );
   status_task :  LED_Blinker (Status);

begin

   STM32.Board.Initialize_LEDs;
   stm32.board.All_LEDs_Off;

   Initialize( status_led ) ;

end support.led ;