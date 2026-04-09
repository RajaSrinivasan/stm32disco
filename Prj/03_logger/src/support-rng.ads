with Interfaces ; 
package support.rng is
   pragma Elaborate_Body(support.rng) ;
   function Random return Interfaces.Unsigned_32 ;
end support.rng ;