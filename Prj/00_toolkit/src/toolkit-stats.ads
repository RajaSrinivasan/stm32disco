with Interfaces.C ;
package toolkit.stats 
  with SPARK_Mode => On
is

   type samples_type is array (Positive range <>) of Interfaces.C.double ;

   -- codemd: begin segment=movavgf caption="Moving average filter"
   -- Ref: https://www.sciencedirect.com/topics/engineering/moving-average-filter
   -- Online computation of a moving average. The discriminant is the length.
   -- simple way to eliminate some noise.
   --
   -- Till all the sample slots are filled up, the moving average will be
   -- based on initialization to 0.0's.
   type bounded_samples_type (max : Positive) is
   record
      samples : samples_type( 1..max ) := (others => 0.0) ;
      next_in : Positive := 1;
      sum : Interfaces.C.double := 0.0 ;
   end record ;

   procedure Append( bs : in out bounded_samples_type ; s : Interfaces.C.double ) 
               with Post => bs.next_in in bs.samples'range ;
   function Mean( bs : bounded_samples_type ) return Interfaces.C.double ;
   -- codemd: end
   
end toolkit.stats ;