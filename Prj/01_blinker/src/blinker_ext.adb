with STM32.Board;  
with STM32.GPIO; 
with status ;

-- Project: blinker_ext
--  In this variation, we use an external LED connected through a GPIO pin
--  The package **status** abstracts the details of the GPIO pin and provides 
--  a simple interface to initialize and toggle the LED. 
procedure Blinker_Ext is
begin
   -- codemd: begin segment=extmainloop caption="Primary loop with external LED"
   status.Initialize( status.LED );
   loop
      delay 0.5;
      status.Toggle ( status.LED );
   end loop;
   -- codemd: end
end Blinker_Ext;
