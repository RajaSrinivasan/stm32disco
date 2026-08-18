with Interfaces ; use Interfaces ;

with toolkit.messages;
package body toolkit.messages is

   function Length (This : Buffer) return Natural is
   begin
      return Natural( This.Stored );
   end Length ;

   function Content( This : Buffer ; IDX : Natural ) return Storage_Element is
   begin
      return This.Storage( Storage_Offset( IDX ) ) ;
   end Content ;

   procedure Clear (This : in out Buffer) is
   begin
      This.Next_Out := 0 ;
      This.Stored := 0 ;
      This.Status := Buffer_Empty ;
      This.Storage := (others => 0);
      Set_False (This.Transmission_Complete);
      Clear_Errors(This) ;
   end Clear ;

   procedure Append (This : in out Buffer; Value : Storage_Element) is
   begin
      -- Wait for a packet begin. Drop everything else
      if This.Stored = 0
      then
         if Value /= packet_begin
         then
            return ;
         end if ;
         This.Next_In := 1 ;
         return ;
      end if ;

      If This.Next_In < PAYLOAD_IDX
      then
         This.Stored := @ + 1 ;
         This.Storage( This.Next_In ) := Value ;
         This.Next_In := @ + 1 ;
         return ;
      end if ;

      if This.Stored < Storage_Count(This.Storage( LEN_IDX )) + PAYLOAD_IDX - 1
      then      
         This.Stored := @ + 1 ;
         This.Storage( This.Next_In ) := Value ;
         This.Next_In := @ + 1 ;
      end if ;

   end Append ;

   procedure Set (This : in out Buffer ; To : Buffer ) is
   begin
      This.Clear ;
      This.Storage( 1..To.Stored ) := To.Storage(1..To.Stored) ;
      This.Stored := To.Stored ;
      -- CalcChecksum (This) ;
      This.Status := Transmitting ;
      This.Next_Out := 0 ;
   end Set ;

   procedure Set (This : in out Buffer ; To : Storage_Array ; Mtype : Message_Type ) is
   begin
      This.Storage( TYPE_IDX ) := Mtype ;
      This.Storage( LEN_IDX ) := To'Length ;
      This.Stored := PAYLOAD_IDX + To'Length - 1 ;
      for i in 0..To'length-1 
      loop
         This.Storage( Storage_Offset(Integer(PAYLOAD_IDX)+i) ) := To( Storage_Offset(I+1) );
      end loop ;
      CalcChecksum (This) ;
      This.Status := Transmitting ;
      This.Next_Out := 0 ;
   end Set ;

   procedure Set (This : in out Buffer ; To : System.Address ; ToLen : Natural ; Mtype : Message_Type ) is
      ToStorage : System.Storage_Elements.Storage_Array( 1..Storage_Offset(ToLen) );
      for ToStorage'Address use To ;
   begin
      Set( This , ToStorage , Mtype );
   end Set ;

   procedure GetNextOut( This : in out Buffer ; Next_Out : out Storage_Element ; Empty : out Boolean ) is
   begin
      If This.Stored = 0
      then
         Next_Out := packet_end ;
         empty := true ;
         return ;
      end if ;
      -- codemd: begin segment=getnextout caption="Determine the next byte to send out"
      If This.Next_Out = 0
      then
         Next_Out := packet_begin ;
         This.Next_Out := 1 ;
         empty := false ;
         return ;
      end if ;
      If This.Next_Out <= This.Stored
      then
         Next_Out := This.Storage( This.Next_Out );
         This.Next_Out := @ + 1 ;
         Empty := false ;
      else
         Next_Out := packet_end ;
         empty := true ;
      end if ;
      -- codemd: end
   end GetNextOut ;

   procedure Get (This : in out Buffer ; To : in out Storage_Array ; Stored : out Natural ; Empty : out Boolean) is
   begin
      if This.Stored = 0
      then
         Stored := 0;
         Empty := true ;
         return ;
      end if ;
      To(To'First .. To'First + This.Stored - 1 ) := This.Storage(1..This.Stored);
      Stored := Natural(This.Stored) ;
      Clear(This) ;
   end Get ;

   procedure Await_Transmission_Complete (This : in out Buffer) is
   begin
      Suspend_Until_True (This.Transmission_Complete);
   end Await_Transmission_Complete;

   procedure Await_Reception_Complete (This : in out Buffer) is
   begin
      Suspend_Until_True (This.Reception_Complete);
   end Await_Reception_Complete;

   procedure Signal_Transmission_Complete (This : in out Buffer) is
   begin
      Set_True (This.Transmission_Complete);
   end Signal_Transmission_Complete;

   procedure Signal_Reception_Complete (This : in out Buffer) is
   begin
      Set_True (This.Reception_Complete);
   end Signal_Reception_Complete;

   procedure Note_Error (This : in out Buffer; Condition : Error_Conditions)
   is
   begin
      This.Error_Status := This.Error_Status or Condition;
   end Note_Error;

   function Errors_Detected (This : Buffer) return Error_Conditions is
   begin
      return This.Error_Status;
   end Errors_Detected;

   procedure Clear_Errors (This : in out Buffer) is
   begin
      This.Error_Status := No_Error_Detected;
   end Clear_Errors;

   function Has_Error
     (This : Buffer ; Condition : Error_Conditions) return Boolean is
   begin
      return (This.Error_Status and Condition) /= 0;
   end Has_Error;

   function CalcChecksum( This : in out Buffer ) return Storage_Element is
      cs : Unsigned_8 := 0 ;
   begin
      for b in 1..This.Stored
      loop
         cs := @ + Unsigned_8( This.Storage( b ) );
      end loop ;
      return Storage_Element(cs) ;
   end CalcChecksum ;

   procedure CalcChecksum( This : in out Buffer ) is
   begin
      This.Stored := @ + 1 ;
      This.Storage( LEN_IDX ) := @ + 1 ;
      This.Storage( This.Stored ) := CalcChecksum(This) ;
   end CalcChecksum ;

   function VerifyChecksum( This : in out Buffer ) return Boolean is
      cs : Storage_Element ;
      oldcs : Storage_Element ;
   begin
      oldcs := This.Storage( This.Stored );
      This.Stored := @ - 1 ;
      cs := CalcChecksum(This);
      This.Stored := @ + 1 ;
      if cs = oldcs
      then
         return true ;
      end if ;
      return false ;
   end VerifyChecksum;

   function Buffer_Status( This : Buffer ) return Status_Type is
   begin
      return This.Status ;
   end Buffer_Status;

   procedure Set_Status( This : in out Buffer ; to : Status_Type) is
   begin
      This.Status := To ;
   end Set_Status;

   function State( This : Buffer ) return Status_Type 
   is
   begin
      return This.Status ;
   end State ;

   function PacketComplete( This : Buffer ) return Boolean is
   begin
      if This.Stored = Storage_Count(This.Storage( LEN_IDX ))
      then
         return true ;
      end if ;
      return false ;
   end PacketComplete;

end toolkit.messages;