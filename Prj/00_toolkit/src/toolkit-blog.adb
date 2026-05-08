package body toolkit.blog is

   function Length (This : Message) return Unsigned_8 is
   begin
      return Unsigned_8(This.Data( LEN_IDX ));
   end Length ;

   procedure Clear (This : in out Message) is
   begin
      This.Data(LEN_IDX) := 0 ;
   end Clear ;

   procedure Transmit( This : in out Message ;
                       Payload : System.Storage_Elements.Storage_Array ;
                       Mtype : Unsigned_8 := 0 ) is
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
   end Transmit ;

   procedure Receive( This : in out Message ) is
   begin
      null ;
   end Receive;

   procedure Get( This : in out Message ;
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

   procedure Await_Transmission_Complete (This : in out Message) is
   begin
      Suspend_Until_True (This.Transmission_Complete);
   end Await_Transmission_Complete;

   procedure Await_Reception_Complete (This : in out Message) is
   begin
      Suspend_Until_True (This.Reception_Complete);
   end Await_Reception_Complete;

end toolkit.blog ;