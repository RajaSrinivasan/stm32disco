with toolkit.messages; use toolkit.messages;
with Ada.Interrupts;   use Ada.Interrupts;
with System;           use System;

package Serial_IO.Binary is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;

   type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
   is
     limited private;

   -- Initiate packet transmission
   -- Wait for Transmission_Complete before proceeding
   procedure Send (This : in out Serial_Port; Msg : not null access Buffer);

   -- Initiate packet reception
   -- Wait for the message signal Reception_Complete and then retrieve
   procedure Receive (This : in out Serial_Port; Msg : not null access Buffer);

private

   -- codemd: begin segment=binserport caption="ADL support adapted for binary transmission"
   protected type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
     with Interrupt_Priority => IRQ_Priority
   is
      --procedure Initialize ;
      procedure Start_Sending (Msg : not null access Buffer);
      procedure Start_Receiving (Msg : not null access Buffer);

   private
      Outgoing_Msg : access Buffer;
      Incoming_Msg : access Buffer;
      procedure Handle_Transmission
      with Inline;
      procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
      with Inline;

      procedure ISR
      with Attach_Handler => IRQ;

   end Serial_Port;
   -- codemd: end

end Serial_IO.Binary;
