with Ada.Interrupts.Names; use Ada.Interrupts.Names;
with System;               use System;

with STM32.Device; use STM32.Device;

with Serial_IO;
with Serial_IO.Nonblocking;
with Message_Buffers;

package body Console is
   pragma SPARK_Mode (Off);

   Prompt : constant String := "nv> ";
   CRLF   : constant String := ASCII.CR & ASCII.LF;

   Peripheral : constant Serial_IO.Peripheral_Descriptor :=
     (Transceiver    => USART_1'Access,
      Transceiver_AF => GPIO_AF_USART1_7,
      Tx_Pin         => PB6,
      Rx_Pin         => PB7);

   COM :
     Serial_IO.Nonblocking.Serial_Port
       (Device       => Peripheral.Transceiver,
        IRQ          => USART1_Interrupt,
        IRQ_Priority => Interrupt_Priority'Last);

   Incoming : aliased Message_Buffers.Message (Physical_Size => 80);
   Outgoing : aliased Message_Buffers.Message (Physical_Size => 160);

   procedure Initialize is
   begin
      Serial_IO.Initialize_Hardware (Peripheral);
      Serial_IO.Configure (COM.Device, Baud_Rate => 115_200);
      Incoming.Set_Terminator (To => ASCII.CR);
   end Initialize;

   procedure Put (This : String) is
   begin
      Message_Buffers.Set (Outgoing, To => This);
      Serial_IO.Nonblocking.Send (COM, Outgoing'Unchecked_Access);
      Outgoing.Await_Transmission_Complete;
   end Put;

   procedure New_Line is
   begin
      Put (CRLF);
   end New_Line;

   procedure Put_Line (This : String) is
   begin
      Put (This);
      Put (CRLF);
   end Put_Line;

   function Receive return String is
   begin
      Put (Prompt);
      Serial_IO.Nonblocking.Receive (COM, Incoming'Unchecked_Access);
      Incoming.Await_Reception_Complete;
      return Incoming.Content;
   end Receive;

end Console;
