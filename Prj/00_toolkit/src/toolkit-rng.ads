with Interfaces;

package toolkit.rng is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;
   function Random return Interfaces.Unsigned_32;
end toolkit.rng;
