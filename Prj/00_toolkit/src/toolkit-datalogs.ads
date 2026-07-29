
with Ada.Interrupts;  use Ada.Interrupts;
with System;          use System;
with STM32.USARTs; use STM32.USARTs;
with toolkit.messages ; use Toolkit.messages ;

package toolkit.datalogs is

   pragma Elaborate_Body;

   type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
   is
     limited private;

   procedure Send (This : in out Serial_Port; Msg : not null access Buffer );
   --  Start sending the content of Msg.all, returning potentially
   --  prior to the completion of the message transmission

private

   protected type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
     with Interrupt_Priority => IRQ_Priority
   is
      procedure Start_Sending (Msg : not null access Buffer );

   private

      Next_Out : Positive;
      Outgoing_Msg : access Buffer ;
      procedure Handle_Transmission
      with Inline;

      Incoming_Msg : access Buffer ;

      procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
      with Inline;

      procedure ISR
      with Attach_Handler => IRQ;

   end Serial_Port;
end toolkit.datalogs ;