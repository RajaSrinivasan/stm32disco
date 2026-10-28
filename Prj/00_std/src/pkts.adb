with Interfaces; use Interfaces;
with Ada.Text_Io ; use Ada.Text_Io ;
with hex ; use hex ;
package body pkts
  with SPARK_Mode => On
is

   procedure SetStatus (This : in out Packet; To : Status_Type) is
   begin
      This.Status := To;
   end SetStatus;

   procedure Clear (This : out Packet) is
   begin
      This :=
        (Status       => Buffer_Empty,
         Storage      => (others => 0),
         Stored       => 0,
         Next_Out     => 0);
   end Clear;

   procedure Set (This : in out Packet; To : Packet) is
   begin
      Clear (This);
      This.Storage (1 .. To.Stored) := To.Storage (1 .. To.Stored);
      This.Stored := To.Stored;
      This.Status := Buffer_Set ;
      This.Next_Out := 0;
   end Set;

   procedure Set
     (This : in out Packet; To : Storage_Array; Mtype : Message_Type)
   is
      Payload_Length : constant Storage_Count := To'Length;
   begin
      This.Storage (TYPE_IDX) := Mtype;
      This.Storage (LEN_IDX) := Storage_Element (Payload_Length);
      --  To'First relative: the old code indexed To from 1 and read outside
      --  the slice for any array not starting there.
      for i in 0 .. Payload_Length - 1 loop
         This.Storage (PAYLOAD_IDX + i) := To (To'First + i);
      end loop;
      This.Stored := PAYLOAD_IDX + Payload_Length ;
      This.Storage(This.Stored) := CalcChecksum (This , This.Stored - 1 );
      This.Status := Transmitting;
      This.Next_Out := 0;
   end Set;

   procedure Append (This : in out Packet; Value : Storage_Element) is
      Slot : Buffer_Index;
   begin

      if This.Status = Buffer_Empty
      then
         if Value = packet_begin then
            This.Status := Receiving ;
         end if;
         return;
      end if ;

      if This.Status /= Receiving
      then
         return ;
      end if ;

      Slot := This.Stored + 1;
      This.Storage (Slot) := Value;
      This.Stored := Slot;

      if This.Stored = Storage_Count(This.Storage(LEN_IDX)) + PAYLOAD_IDX - 1
      then
         if VerifyChecksum(This)
         then
            This.Status := Received ;
         else
            This.Status := ChecksumError ;
         end if ;
         if Debug
         then
            Put( hex.Image(Unsigned_8(Value)) ); Put("?"); 
            Put( hex.Image(Unsigned_8(This.Status)) & "?" &
               hex.Image(This.Storage(LEN_IDX)) & "?" &
               hex.Image(Unsigned_8(This.Stored)) & "?" &
               hex.Image(This.Storage(Slot)) ) ; 
            Flush ;   
         end if ;
      end if ;
   end Append;

   procedure GetNextOut
     (This     : in out Packet;
      Next_Out : out Storage_Element;
      Empty    : out Boolean) is
   begin
      if This.Stored = 0 then
         Next_Out := packet_end;
         empty := true;
         return;
      end if;
      -- codemd: begin segment=getnextout caption="Determine the next byte to send out"
      if This.Next_Out = 0 then
         Next_Out := packet_begin;
         This.Next_Out := 1;
         empty := false;
         return;
      end if;
      if This.Next_Out <= This.Stored then
         Next_Out := This.Storage (This.Next_Out);
         This.Next_Out := This.Next_Out + 1;
         Empty := false;
      else
         Next_Out := packet_end;
         empty := true;
      end if;
      -- codemd: end
   end GetNextOut;
   procedure Retrieve
     (This   : in out Packet;
      payload     : in out Storage_Array;
      payloadlen : out System.Storage_Elements.Storage_Count ;
      mtype : out System.Storage_Elements.Storage_Element ) is
   begin
      if This.Stored = 0 then
         payloadlen := 0;
         payload := (others => 0) ;
         mtype := 0 ;
         Clear(This) ;
         return;
      end if;
      mtype := This.Storage( TYPE_IDX ) ;
      payloadlen := Storage_Count(This.Storage( LEN_IDX )) ;
      if Debug
      then
         Put( mtype'Image ); Put( " ! ");
         Put( payloadlen'Image ); Put( " ! ");
         Put( Payload'Length'Image ); Put( " ! "); 
         Put( Integer(This.Storage(LEN_IDX))'Image ) ; Put(" ! "); Flush ;
      end if ;
      payload(payload'first..payloadlen) := 
                    This.Storage( PAYLOAD_IDX..
                                  PAYLOAD_IDX + Storage_Offset(This.Storage(LEN_IDX)) - 1 );
      Clear(This) ;
   end Retrieve ;

   function CalcChecksum
     (This : Packet; Upto : Buffer_Count) return Storage_Element
   is
      cs : Unsigned_8 := 0;
   begin
      for b in 1 .. Upto loop
         cs := @ + Unsigned_8 (This.Storage (b));
      end loop;
      return Storage_Element (cs);
   end CalcChecksum;

   function VerifyChecksum (This : Packet) return Boolean is
   begin
      return CalcChecksum (This, This.Stored - 1) = This.Storage (This.Stored) ;
   end VerifyChecksum;

   function PacketComplete (This : Packet) return Boolean is
   begin
      --  LENGTH counts the payload plus the trailing checksum byte, and sits
      --  behind the MTYPE and LENGTH bytes in Storage. The old comparison
      --  omitted that offset and so never agreed with what Append accepts.
      return
        This.Stored >= PAYLOAD_IDX - 1
        and then This.Stored
                 = Storage_Count (This.Storage (LEN_IDX)) + PAYLOAD_IDX - 1;
   end PacketComplete;

end pkts ;
