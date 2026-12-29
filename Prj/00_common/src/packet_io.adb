with Interfaces; use Interfaces;

package body Packet_IO
  with SPARK_Mode => On
is

   function Wire_Length_Valid (This : Packet) return Boolean is
     (This.Stored >= Buffer_Count (LEN_IDX)
      and then Natural (This.Storage (LEN_IDX)) in 1 .. MAX_WIRE_LENGTH);

   procedure Set_Status (This : in out Packet; To : Status_Type) is
   begin
      This.Status := To;
   end Set_Status;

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
         Next_Out     => 0,
         Synced       => False,
         Error_Status => No_Error_Detected);
   end Clear;

   procedure Append (This : in out Packet; Value : Storage_Element) is
      Slot : Buffer_Index;
   begin
      -- Wait for a packet begin. Drop everything else.
      -- The marker itself is never stored.
      if not This.Synced then
         if Value = packet_begin then
            This.Synced := True;
            This.Status := Receiving;
         end if;
         return;
      end if;

      -- A finished packet, good or bad, accepts nothing further until Clear.
      if This.Status = Received or else This.Status = ChecksumError then
         return;
      end if;

      -- Storage is full: nothing further can be accepted.
      if This.Stored = MAX_SIZE then
         This.Status := ChecksumError;
         return;
      end if;

      Slot := This.Stored + 1;
      This.Storage (Slot) := Value;
      This.Stored := Slot;

      if This.Stored >= Buffer_Count (LEN_IDX) then
         if not Wire_Length_Valid (This) then
            --  LENGTH 0 or a length that cannot fit in Storage can never
            --  become a well-formed packet. Finish now so the receiver wakes.
            This.Status := ChecksumError;
         elsif This.Stored
           = Storage_Count (This.Storage (LEN_IDX)) + PAYLOAD_IDX - 1
         then
            if VerifyChecksum (This) then
               This.Status := Received;
            else
               This.Status := ChecksumError;
            end if;
         end if;
      end if;
   end Append;

   procedure Set (This : in out Packet; To : Packet) is
   begin
      This := To;
      This.Next_Out := 0;
   end Set;

   procedure Set
     (This : in out Packet; To : Storage_Array; Mtype : Message_Type)
   is
      Payload_Len : constant Storage_Count := To'Length;
   begin
      Clear (This);
      This.Storage (TYPE_IDX) := Mtype;
      This.Storage (LEN_IDX) := Storage_Element (Payload_Len);
      --  To'First relative: the old code indexed To from 1 and read outside
      --  the slice for any array not starting there.
      for i in 0 .. Payload_Len - 1 loop
         This.Storage (PAYLOAD_IDX + i) := To (To'First + i);
      end loop;
      This.Stored := PAYLOAD_IDX + Payload_Len - 1;
      CalcChecksum (This);
      This.Status := Transmitting;
      This.Next_Out := 0;
      This.Synced := False;
   end Set;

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

   procedure Get
     (This   : in out Packet;
      To     : in out Storage_Array;
      Stored : out Natural;
      Empty  : out Boolean) is
   begin
      if This.Stored = 0 then
         Stored := 0;
         Empty := true;
         return;
      end if;
      To (To'First .. To'First + This.Stored - 1) :=
        This.Storage (1 .. This.Stored);
      Stored := Natural (This.Stored);
      --  The old code left Empty unset on this path.
      Empty := false;
      Clear (This);
   end Get;

   procedure Retrieve
     (This       : in out Packet;
      payload    : in out Storage_Array;
      payloadlen : out Storage_Count;
      mtype      : out Message_Type)
   is
      Pay_Len : Natural;
   begin
      payloadlen := 0;
      mtype := 0;
      if This.Stored = 0 then
         Clear (This);
         return;
      end if;

      if This.Stored >= Buffer_Count (TYPE_IDX) then
         mtype := This.Storage (TYPE_IDX);
      end if;

      --  Conservative receive policy: only a checksum-clean packet yields a
      --  payload. The caller is expected to inspect Status before Retrieve
      --  if it needs to distinguish ChecksumError from an empty buffer.
      if This.Status /= Received then
         Clear (This);
         return;
      end if;

      Pay_Len := Payload_Length (This);
      if Pay_Len > 0 then
         payload (1 .. Storage_Offset (Pay_Len)) :=
           This.Storage
             (PAYLOAD_IDX .. PAYLOAD_IDX + Storage_Offset (Pay_Len) - 1);
      end if;
      payloadlen := Storage_Count (Pay_Len);
      Clear (This);
   end Retrieve;

   procedure Note_Error (This : in out Packet; Condition : Error_Conditions) is
   begin
      This.Error_Status := This.Error_Status or Condition;
   end Note_Error;

   function Errors_Detected (This : Packet) return Error_Conditions is
   begin
      return This.Error_Status;
   end Errors_Detected;

   procedure Clear_Errors (This : in out Packet) is
   begin
      This.Error_Status := No_Error_Detected;
   end Clear_Errors;

   function Has_Error
     (This : Packet; Condition : Error_Conditions) return Boolean is
   begin
      return (This.Error_Status and Condition) /= 0;
   end Has_Error;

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

   procedure CalcChecksum (This : in out Packet) is
      Slot : constant Buffer_Index := This.Stored + 1;
   begin
      --  LENGTH is bumped first so that it is covered by the sum, matching
      --  what VerifyChecksum recomputes on the receiving side. Summing over
      --  1 .. Slot - 1 rather than 1 .. Slot also drops the old code's
      --  dependence on the not-yet-written checksum slot holding zero.
      This.Storage (LEN_IDX) := @ + 1;
      This.Stored := Slot;
      This.Storage (Slot) := CalcChecksum (This, Slot - 1);
   end CalcChecksum;

   function VerifyChecksum (This : Packet) return Boolean is
   begin
      return CalcChecksum (This, This.Stored - 1) = This.Storage (This.Stored);
   end VerifyChecksum;

   function PacketComplete (This : Packet) return Boolean is
   begin
      --  Completion is the receive status set by Append: Received when the
      --  checksum matches, ChecksumError when it does not or LENGTH is
      --  unusable. LENGTH counts the payload plus the trailing checksum.
      return This.Status = Received or else This.Status = ChecksumError;
   end PacketComplete;

end Packet_IO;
