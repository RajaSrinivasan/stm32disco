with stm32.USARTS; use stm32.USARTS;
package body toolkit.blog is

   function Length (This : BinaryMessage'Class) return Storage_Offset is
   begin
      return Storage_Offset(This.Data( LEN_IDX )) ;
   end Length ;

   procedure Clear (This : in out BinaryMessage'Class) is
   begin
      This.Data(LEN_IDX) := 0 ;
   end Clear ;

   procedure Setup( This : in out BinaryMessage'Class ;
                    Payload : Storage_Array ; 
                    Mtype : Storage_Element ) is
   begin
      This.Data( BEG_IDX ) := packet_begend ;
      This.Data( LEN_IDX ) := payload'length ;
      This.Data( TYPE_IDX ) := Mtype ;
      for pl in payload'Range
      loop
         This.Data( PAYLOAD_IDX - 1 + pl ) := Payload(pl) ;
      end loop ;
      -- Compute Checksum
      This.Next_Idx := 1 ;
   end Setup ;

   procedure Get( This : in out BinaryMessage'Class ;
                  Payload : out Storage_Array ;
                  Mtype : out Storage_Element ;
                  Payload_length : out Storage_Offset ) is
   begin     
      Mtype := This.Data( TYPE_IDX ) ;
      for pl in 1..Storage_Offset(This.Data( LEN_IDX ))
      loop
         Payload(pl) := This.Data( PAYLOAD_IDX - 1 + pl ) ;
      end loop ;
      Payload_Length := Storage_Offset(This.Data( LEN_IDX ));
      Clear( This ) ;
   end Get ;

   procedure Next(This : in out BinaryMessage'Class ;
                  tosend : out Storage_Element ;
                  done : out boolean ) is
   begin
      if This.Next_Idx = 0 or 
         This.Next_Idx > Storage_Offset(This.Data( LEN_IDX )) + MSG_OVERHEAD 
      then
         Clear( This ) ;
         done := true ;
         tosend := 0 ;
      else
         done := false ;
         tosend := This.Data(This.Next_Idx) ;
         This.Next_Idx := This.Next_Idx + 1 ;
      end if ;
   end Next ;

   procedure Received( This : in out BinaryMessage'Class ;
                       input : Storage_Element ;
                       done : out boolean ) is
   begin
      if This.Next_Idx = 1 then
         if Input = packet_begend then
            This.Data(BEG_IDX) := input ;
            This.Next_Idx := This.Next_Idx + 1 ;
         end if ;
         done := false ;
         return ;
      end if ;
      If This.Next_Idx > Storage_Offset(This.Data( LEN_IDX )) + MSG_OVERHEAD then
         -- compute CRC and set error status if needed
         done := true ;
         return ;
      end if ;
      This.Data(This.Next_Idx) := input ;
      This.Next_Idx := This.Next_Idx + 1 ;
      done := false ;
   end Received ;
   procedure Note_Error (This : in out  BinaryMessage'Class; Condition : Error_Conditions) is
   begin
      This.Error_Status := This.Error_Status or Condition ;
   end Note_Error;

end toolkit.blog ;