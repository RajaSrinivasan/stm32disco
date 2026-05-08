package body toolkit.blog.serial_io is

   procedure Transmit( This : in out Serial_Io_Message ;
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

   procedure Receive( This : in out Serial_Io_Message ) is
   begin
      null ;
   end Receive;

   procedure Await_Transmission_Complete (This : in out Serial_Io_Message) is
   begin
      Suspend_Until_True (This.Transmission_Complete);
   end Await_Transmission_Complete;

   procedure Await_Reception_Complete (This : in out Serial_Io_Message) is
   begin
      Suspend_Until_True (This.Reception_Complete);
   end Await_Reception_Complete;

end toolkit.blog.serial_io ;