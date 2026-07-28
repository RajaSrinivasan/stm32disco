with System.Storage_Elements ; use System.Storage_Elements ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;

with Serial_IO; use Serial_IO;

package toolkit.messages is
   pragma Elaborate_Body;

   type Buffer (MAX_SIZE : Storage_Offset := 128) is 
                    tagged limited private;

   function Length (This : Buffer) return Natural 
      with Inline;

   function Content( This : Buffer ; IDX : Natural ) return Storage_Element
      with Pre => IDX <= Length(This) ,
      Inline;

   procedure Clear (This : in out Buffer)
      with Post => Length (This) = 0 , 
      Inline;

   procedure Set (This : in out Buffer ; To : Storage_Array )
   with
     Pre =>  To'Length <= This.MAX_SIZE and Length(This) < Natural(This.MAX_SIZE) ,
     Post => Length( This ) <= Natural(This.MAX_SIZE) ,
     Inline;
   procedure Get( This : in out Buffer ; Next_Out : out Storage_Element ; Empty : out Boolean) ;

   procedure Append (This : in out Buffer; Value : Storage_Element)
   with
     Post => Content (This, Length (This)) = Value ,
     Inline;

   procedure Get (This : in out Buffer ; To : in out Storage_Array ; Stored : out Natural ; Empty : out Boolean)
   with
     Pre =>  Length(This) < Natural(To'Length) ,
     Post => Length(This) = 0 ,
     Inline;

   procedure Await_Transmission_Complete (This : in out Buffer)
   with Inline;


   procedure Await_Reception_Complete (This : in out Buffer)
   with Inline;


   procedure Signal_Transmission_Complete (This : in out Buffer)
   with Inline;

   procedure Signal_Reception_Complete (This : in out Buffer)
   with Inline;

   procedure Note_Error (This : in out Buffer; Condition : Error_Conditions)
   with Inline;

   function Errors_Detected (This : Buffer) return Error_Conditions
   with Inline;

   procedure Clear_Errors (This : in out Buffer)
   with Inline;

   function Has_Error
     (This : Buffer; Condition : Error_Conditions) return Boolean
   with Inline;

private

   type Buffer (MAX_SIZE : Storage_Offset := 128) is tagged limited 
   record
      Storage : Storage_Array( 1..MAX_SIZE );
      Stored : Storage_Count := 0 ;
      Next_Out : Storage_Offset := 0 ;
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;     
   end record ;

end toolkit.messages;
