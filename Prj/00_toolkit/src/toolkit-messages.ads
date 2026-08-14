with System.Storage_Elements ; use System.Storage_Elements ;
with Ada.Synchronous_Task_Control; use Ada.Synchronous_Task_Control;

with Serial_IO; use Serial_IO;

package toolkit.messages is
   pragma Elaborate_Body;

   -- codemd: begin segment=msgspec caption="Specification for messages"
   -- Application message types should be chosen not to clash with
   -- standard message types - identified as #8x#
   subtype Message_Type is Storage_Element ;
   Msg_Sync : constant Message_Type      := 16#80# ;
   Msg_DateTime : constant Message_Type  := 16#81# ;
   
   subtype Special_Bytes is Storage_Element ;
   packet_begin : constant Special_Bytes := 16#55# ;
   packet_escape : constant Special_Bytes := 16#aa# ;          -- reserved for future
   packet_end : constant Special_Bytes := 16#00# ;             -- reserved for future

   -- Application uses these Indices into the buffer to set the message type
   -- and Length
   -- Payload is nanoprotobuf encoded payload.
   -- Checksum follows the Payload

   -- +-------------+
   -- |     #55#    |     <- Implicitly transmitted
   -- |    MTYPE    |
   -- |   LENGTH    |     <- No overheads. Payload only
   -- |   PAYLOAD   |     <- Begin Checksum calc here
   -- |     ..      |
   -- |     ..      |     <- End of Checksum calc
   -- |   CHECKSUM  |
   -- +-------------+
   -- codemd: end

   TYPE_IDX : constant Storage_Offset := 1;
   LEN_IDX : constant Storage_Offset := 2;
   PAYLOAD_IDX : constant Storage_Offset := 3 ;

   subtype Status_Type is Storage_Element ;
   Buffer_Empty : constant Status_Type := 16#01# ;
   Transmitting : constant Status_Type := 16#10# ;
   Transmitted : constant Status_Type := 16#11# ;

   Receiving : constant Status_Type := 16#20# ;
   Received : constant Status_Type := 16#21# ;
   ChecksumError : constant Status_TYpe := 16#22# ;

   MAX_SIZE : constant := 128 ;
   type Buffer is tagged limited private;
   type BufferPtr is access all Buffer ;

   function Length (This : Buffer) return Natural 
      with Inline;

   function Content( This : Buffer ; IDX : Natural ) return Storage_Element
      with Pre => IDX <= Length(This) ,
      Inline;

   procedure Clear (This : in out Buffer)
      with Post => Length (This) = 0 , 
      Inline;

   function State( This : Buffer ) return Status_Type 
      with Inline ;

   procedure Set (This : in out Buffer ; To : Buffer) 
   with 
      Post => Length(This) = Length(To) ;

   procedure Set (This : in out Buffer ; To : Storage_Array ; Mtype : Message_Type )
   with
       Pre =>  To'Length <= MAX_SIZE and Length(This) < MAX_SIZE ,
       Post => Length( This ) <= MAX_SIZE ;

   procedure Set (This : in out Buffer ; To : System.Address ; ToLen : Natural ; Mtype : Message_Type) 
     with
       Pre =>  Length(This) <= MAX_SIZE ,
       Post => Length(This) = toLen ;

   procedure Append (This : in out Buffer; Value : Storage_Element)
   with
     Post => Content (This, Length (This)) = Value ,
     Inline;



   procedure GetNextOut( This : in out Buffer ; Next_Out : out Storage_Element ; Empty : out Boolean) ;
   procedure Get( This : in out Buffer ; Next_Out : out Storage_Element ; Empty : out Boolean) 
             renames GetNextOut ;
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

   procedure Set_Status( This : in out Buffer ; to : Status_Type )
   with inline ;

   function Buffer_Status( This : Buffer ) return Status_Type
   with inline ;

private

   type Buffer is tagged limited 
   record
      Status : Status_Type := Buffer_Empty ;
      Storage : Storage_Array( 1..MAX_SIZE );
      Stored : Storage_Count := 0 ;
      Next_Out : Storage_Offset := 0 ;
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;     
   end record ;
   function CalcChecksum( This : in out Buffer ) return Storage_Element ;
   procedure CalcChecksum( This : in out Buffer );                      -- Calculate and store the checksum
   function VerifyChecksum( This : in out Buffer ) return Boolean ;     -- Calc checksum and compare with received checksum
                                                                        -- Clear the buffer and drop if checksum fails

end toolkit.messages;
