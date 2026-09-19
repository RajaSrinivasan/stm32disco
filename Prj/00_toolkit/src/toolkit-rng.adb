with STM32.RNG.Interrupts; use STM32.RNG.Interrupts;

package body toolkit.rng is
   pragma SPARK_Mode (Off);
   function Random return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32 (STM32.RNG.Interrupts.Random);
   end Random;
begin
   Initialize_RNG;
end toolkit.rng;
