with STM32.Board;  
with STM32.GPIO; 
with STM32.Device;

-- codemd: begin segment=extledspec caption="External LED specification"
package status is
   LED : STM32.Board.User_LED renames STM32.Device.PC1 ;
   procedure Initialize( dev : in out STM32.Board.User_LED);
   procedure Toggle( dev : in out STM32.Board.User_LED) ;
end status ;
-- codemd: end