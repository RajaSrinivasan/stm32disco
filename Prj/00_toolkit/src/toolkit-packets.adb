with Interfaces; use Interfaces;

package body Toolkit.Packets
  with SPARK_Mode => On
is

   procedure Set_Status (This : in out Packet; To : Status_Type) is
   begin
      This.Status := To;
   end Set_Status;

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
         end if;
         return;
      end if;

      -- Storage is full: nothing further can be accepted.
      if This.Stored = MAX_SIZE then
         return;
      end if;

      -- Once MTYPE and LENGTH are in, stop at the announced length.
      -- LENGTH counts the payload plus the trailing checksum byte.
      if This.Stored >= PAYLOAD_IDX - 1
        and then This.Stored
                 >= Storage_Count (This.Storage (LEN_IDX)) + PAYLOAD_IDX - 1
      then
         return;
      end if;

      Slot := This.Stored + 1;
      This.Storage (Slot) := Value;
      This.Stored := Slot;
   end Append;

   procedure Set (This : in out Packet; To : Packet) is
   begin
      Clear (This);
      This.Storage (1 .. To.Stored) := To.Storage (1 .. To.Stored);
      This.Stored := To.Stored;
      This.Status := Transmitting;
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
      This.Stored := PAYLOAD_IDX + Payload_Length - 1;
      CalcChecksum (This);
      This.Status := Transmitting;
      This.Next_Out := 0;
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
      --  LENGTH counts the payload plus the trailing checksum byte, and sits
      --  behind the MTYPE and LENGTH bytes in Storage. The old comparison
      --  omitted that offset and so never agreed with what Append accepts.
      return
        This.Stored >= PAYLOAD_IDX - 1
        and then This.Stored
                 = Storage_Count (This.Storage (LEN_IDX)) + PAYLOAD_IDX - 1;
   end PacketComplete;

end Toolkit.Packets;
