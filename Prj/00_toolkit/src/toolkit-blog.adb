with stm32.USARTS; use stm32.USARTS;
package body toolkit.blog is

   function Length (This : Message'Class) return Unsigned_8 is
   begin
      return Unsigned_8(This.Data( LEN_IDX ));
   end Length ;

   procedure Clear (This : in out Message'Class) is
   begin
      This.Data(LEN_IDX) := 0 ;
   end Clear ;
   procedure Setup( This : in out Message'Class ;
                    Payload : Storage_Array ; 
                    Mtype : Unsigned_8 ) is
   begin
      This.Data( BEG_IDX ) := Storage_Element(packet_begin) ;
      This.Data( LEN_IDX ) := Storage_Element(payload'length) ;
      This.Data( TYPE_IDX ) := Storage_Element(Mtype) ;
      for pl in payload'Range
      loop
         This.Data( PAYLOAD_IDX - 1 + pl ) := Storage_Element(Payload(pl)) ;
      end loop ;
      -- Compute CRC
      This.Next_Idx := 1 ;
   end Setup ;

   procedure Next(This : in out Message'Class ;
                  tosend : out Storage_Element ;
                  done : out boolean ) is
   begin
      if This.Next_Idx = 0 or 
         This.Next_Idx > Integer(Storage_Offset(This.Data( LEN_IDX )) + Overhead )
      then
         Clear( This ) ;
         done := true ;
         tosend := 0 ;
      else
         done := false ;
         tosend := This.Data(Storage_Offset(This.Next_Idx)) ;
         This.Next_Idx := This.Next_Idx + 1 ;
      end if ;
   end Next ;

   procedure Received( This : in out Message'Class ;
                       input : Storage_Element ;
                       done : out boolean ) is
   begin
      if This.Next_Idx = 1 then
         if Unsigned_8(Input) = packet_begin then
            This.Data(BEG_IDX) := input ;
            This.Next_Idx := This.Next_Idx + 1 ;
         end if ;
         done := false ;
         return ;
      end if ;
      This.Data(Storage_Offset(This.Next_Idx)) := input ;
      This.Next_Idx := This.Next_Idx + 1 ;
      If This.Next_Idx > Integer(Storage_Offset(This.Data( LEN_IDX )) + Overhead) then
         -- compute CRC and set error status if needed
         done := true ;
         return ;
      end if ;
      done := false ;
   end Received ;

   procedure Get( This : in out Message'Class ;
                  Payload : out Storage_Array ;
                  Mtype : out Unsigned_8 ;
                  Payload_length : out Storage_Offset ) is
   begin     
      Mtype := Unsigned_8(This.Data( TYPE_IDX )) ;
      for pl in 1..Storage_Offset(This.Data( LEN_IDX ))
      loop
         Payload(pl) := This.Data( PAYLOAD_IDX - 1 + pl ) ;
      end loop ;
      Payload_Length := Storage_Offset(This.Data( LEN_IDX ));
      Clear( This ) ;
   end Get ;

end toolkit.blog ;