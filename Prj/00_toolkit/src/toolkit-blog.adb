package body toolkit.blog is

   function Length (This : Message'Class) return Unsigned_8 is
   begin
      return Unsigned_8(This.Data( LEN_IDX ));
   end Length ;

   procedure Clear (This : in out Message'Class) is
   begin
      This.Data(LEN_IDX) := 0 ;
   end Clear ;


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