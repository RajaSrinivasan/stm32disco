package body toolkit.stats is
   use Interfaces.C ;
   procedure Append( bs : in out bounded_samples_type ; s : Interfaces.C.double ) is
   begin
      bs.sum := bs.sum + s - bs.samples( bs.last_in ) ;
   end Append ;

   function Mean( bs : bounded_samples_type ) return Interfaces.C.double is
   begin
      return bs.sum / Interfaces.c.double(bs.max) ;
   end Mean ;
end toolkit.stats;