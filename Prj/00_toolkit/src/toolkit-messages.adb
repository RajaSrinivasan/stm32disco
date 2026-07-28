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
      This.Stored := 0 ;
      Clear_Errors(This) ;
   end Clear ;

   procedure Append (This : in out Buffer; Value : Storage_Element) is
   begin
      This.Stored := @ + 1 ;
      This.Storage( This.Stored ) := Value ;
   end Append ;

   procedure Set (This : in out Buffer ; To : Storage_Array ) is
   begin
      This.Stored := To'Length ;
      This.Storage( 1..To'Length ) := To ;
      This.Next_Out := 0 ;
   end Set ;

   procedure Get( This : in out Buffer ; Next_Out : out Storage_Element ; Empty : out Boolean ) is
   begin
      If This.Next_Out < This.Stored
      then
         Next_Out := This.Storage( This.Next_Out );
         Next_Out := @ + 1 ;
         Empty := false ;
      else
         Empty := true ;
      end if ;
   end Get ;

   procedure Get (This : in out Buffer ; To : in out Storage_Array ; Stored : out Natural ; Empty : out Boolean) is
   begin
      if This.Stored = 0
      then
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

end toolkit.messages;