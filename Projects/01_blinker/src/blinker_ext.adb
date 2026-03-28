with STM32.Board;  
with STM32.GPIO; 
with status ;

procedure Blinker_Ext is
begin
   status.Initialize( status.LED );
   loop
      delay 0.5;
      status.Toggle ( status.LED );
   end loop;
end Blinker_Ext;
