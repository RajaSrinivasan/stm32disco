package body toolkit.stats is
   use Interfaces.C ;
   procedure Append( bs : in out bounded_samples_type ; s : Interfaces.C.double ) is
      sampleout : Interfaces.C.double ;
   begin
      sampleout := bs.samples( bs.next_in ) ;
      bs.next_in := bs.next_in + 1 ;
      if bs.next_in > bs.max
      then
         bs.next_in := bs.samples'first ;
      end if ;
      bs.samples( bs.next_in ) := s ;
      bs.sum := bs.sum + s - sampleout ;
   end Append ;

   function Mean( bs : bounded_samples_type ) return Interfaces.C.double is
   begin
      return bs.sum / Interfaces.c.double(bs.max) ;
   end Mean ;
end toolkit.stats;