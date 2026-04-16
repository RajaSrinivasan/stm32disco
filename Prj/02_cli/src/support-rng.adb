with STM32.RNG.Interrupts ; use STM32.RNG.Interrupts ;
package body support.rng Is 
   -- codemd: begin segment=funcrandom caption="Use the hardware RNG from STM32"
   function Random return Interfaces.Unsigned_32 is 
   begin
      return Interfaces.Unsigned_32(STM32.RNG.Interrupts.Random) ;
   end Random ;
   -- codemd: end
begin
   Initialize_RNG ;
end support.rng ;