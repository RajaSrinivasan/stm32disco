with Interfaces.C ;
package toolkit.stats is

   type samples_type is array (Positive range <>) of Interfaces.C.double ;
   type bounded_samples_type (max : Positive) is
   record
      samples : samples_type( 1..max ) := (others => 0.0) ;
      last_in : Natural := 0 ;
      sum : Interfaces.C.double := 0.0 ;
   end record ;
   procedure Append( bs : in out bounded_samples_type ; s : Interfaces.C.double ) ;
   function Mean( bs : bounded_samples_type ) return Interfaces.C.double ;
end toolkit.stats ;