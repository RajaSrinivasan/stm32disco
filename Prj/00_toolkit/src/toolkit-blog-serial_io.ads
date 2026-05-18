with Ada.Interrupts;  use Ada.Interrupts;
with System;          use System;
with Serial_IO;                    use Serial_IO;
with stm32.usarts ; use stm32.usarts;
with stm32_svd.usart; use stm32_svd.usart ;
package toolkit.blog.serial_io is

   type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
   is
     limited private;

    type Serial_Io_Message is new BinaryMessage with 
    record
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;
    end record ; 

   procedure Transmit( This : in out Serial_Io_Message ;
                       Payload : System.Storage_Elements.Storage_Array ;
                       Mtype : Storage_Element := 0 ) ;

   procedure Receive( This : in out Serial_Io_Message ) ; 

   procedure Await_Transmission_Complete (This : in out Serial_Io_Message) with Inline;
   --  Used for non-blocking output, to wait until the last char has been sent.

   procedure Await_Reception_Complete (This : in out Serial_Io_Message) with Inline;
   --  Used for non-blocking input, to wait until the last char has been
   --  received (end of message recognized)

   procedure Note_Error (This : in out Serial_Io_Message; Condition : Error_Conditions)
   with Inline;

private

   protected type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
     with Interrupt_Priority => IRQ_Priority
   is

      procedure Start_Sending (Msg : not null access Serial_Io_Message);

      procedure Start_Receiving (Msg : not null access Serial_Io_Message);

   private

      Next_Out : Positive;
      Outgoing_Msg : access Serial_Io_Message;
      Incoming_Msg : access Serial_Io_Message;

      procedure Handle_Transmission
      with Inline;
      procedure Handle_Reception
      with Inline;
      procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
      with Inline;

      procedure ISR
      with Attach_Handler => IRQ;

   end Serial_Port;

end toolkit.blog.serial_io ;
