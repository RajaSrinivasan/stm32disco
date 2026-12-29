package body toolkit.messages is
   pragma SPARK_Mode (Off);

   package Pk renames Toolkit.Packets;

   function Length (This : Buffer) return Natural is
   begin
      return Pk.Length (This.Data);
   end Length;

   function Content (This : Buffer; IDX : Natural) return Storage_Element is
   begin
      return Pk.Content (This.Data, IDX);
   end Content;

   procedure Clear (This : in out Buffer) is
   begin
      Pk.Clear (This.Data);
      Set_False (This.Transmission_Complete);
   end Clear;

   procedure Append (This : in out Buffer; Value : Storage_Element) is
   begin
      Pk.Append (This.Data, Value);
   end Append;

   procedure Set (This : in out Buffer; To : Buffer) is
   begin
      Set_False (This.Transmission_Complete);
      Pk.Set (This.Data, To.Data);
   end Set;

   procedure Set
     (This : in out Buffer; To : Storage_Array; Mtype : Message_Type) is
   begin
      Pk.Set (This.Data, To, Mtype);
   end Set;

   --  An overlay onto caller-supplied storage is outside SPARK; this is the
   --  boundary, and what it forwards to is proved.
   procedure Set
     (This  : in out Buffer;
      To    : System.Address;
      ToLen : Natural;
      Mtype : Message_Type)
   is
      ToStorage :
        System.Storage_Elements.Storage_Array (1 .. Storage_Offset (ToLen));
      for ToStorage'Address use To;
   begin
      Set (This, ToStorage, Mtype);
   end Set;

   procedure GetNextOut
     (This     : in out Buffer;
      Next_Out : out Storage_Element;
      Empty    : out Boolean) is
   begin
      Pk.GetNextOut (This.Data, Next_Out, Empty);
   end GetNextOut;

   procedure Get
     (This     : in out Buffer;
      Next_Out : out Storage_Element;
      Empty    : out Boolean) is
   begin
      Pk.GetNextOut (This.Data, Next_Out, Empty);
   end Get;

   procedure Get
     (This   : in out Buffer;
      To     : in out Storage_Array;
      Stored : out Natural;
      Empty  : out Boolean) is
   begin
      Pk.Get (This.Data, To, Stored, Empty);
      if not Empty then
         Set_False (This.Transmission_Complete);
      end if;
   end Get;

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

   procedure Note_Error (This : in out Buffer; Condition : Error_Conditions) is
   begin
      Pk.Note_Error (This.Data, Condition);
   end Note_Error;

   function Errors_Detected (This : Buffer) return Error_Conditions is
   begin
      return Pk.Errors_Detected (This.Data);
   end Errors_Detected;

   procedure Clear_Errors (This : in out Buffer) is
   begin
      Pk.Clear_Errors (This.Data);
   end Clear_Errors;

   function Has_Error
     (This : Buffer; Condition : Error_Conditions) return Boolean is
   begin
      return Pk.Has_Error (This.Data, Condition);
   end Has_Error;

   function Buffer_Status (This : Buffer) return Status_Type is
   begin
      return Pk.State (This.Data);
   end Buffer_Status;

   procedure Set_Status (This : in out Buffer; to : Status_Type) is
   begin
      Pk.Set_Status (This.Data, To);
   end Set_Status;

   function State (This : Buffer) return Status_Type is
   begin
      return Pk.State (This.Data);
   end State;

   function Status (This : Buffer) return Status_Type is
   begin
      return Pk.Status (This.Data);
   end Status;

   function Payload_Length (This : Buffer) return Natural is
   begin
      return Pk.Payload_Length (This.Data);
   end Payload_Length;

   procedure Retrieve
     (This       : in out Buffer;
      payload    : in out Storage_Array;
      payloadlen : out Storage_Count;
      mtype      : out Message_Type) is
   begin
      Pk.Retrieve (This.Data, payload, payloadlen, mtype);
   end Retrieve;

   function PacketComplete (This : Buffer) return Boolean is
   begin
      return Pk.PacketComplete (This.Data);
   end PacketComplete;

end toolkit.messages;
