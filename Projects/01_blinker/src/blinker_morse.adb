with STM32.Board;  
with STM32.GPIO; 
with status ;
with Morsecode ;

procedure Blinker_morse is
   message : constant String := "A" ;
begin
   status.Initialize( status.LED );
   for c of message loop
      Morsecode.Generate (c, status.LED);
   end loop;
end Blinker_morse ;
