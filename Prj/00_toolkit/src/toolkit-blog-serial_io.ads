with Ada.Interrupts;  use Ada.Interrupts;
with System;          use System;
with Serial_IO;                    use Serial_IO;
with stm32.usarts ; use stm32.usarts;
with stm32_svd.usart; use stm32_svd.usart ;
package toolkit.blog.serial_io is

    type Serial_Io_Message is new BinaryMessage with 
    record
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;
    end record ; 
   protected type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
     with Interrupt_Priority => IRQ_Priority
   is
      procedure Transmit( Payload : System.Storage_Elements.Storage_Array ;
                          Mtype : Storage_Element := 0 ) ;
      procedure Await_Transmission_Complete with Inline;
      procedure Start_Receiving ; -- (Msg : not null access Serial_Io_Message);
      procedure Await_Reception_Complete with Inline;

   private

      Next_Out : Positive;
      Outgoing_Msg : Serial_Io_Message;
      Incoming_Msg :  Serial_Io_Message;

      procedure Handle_Transmission
      with Inline;
      procedure Handle_Reception
      with Inline;
      procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
      with Inline;

      procedure ISR
      with Attach_Handler => IRQ;

   end Serial_Port;

   procedure Note_Error (This : in out Serial_Io_Message; Condition : Error_Conditions)
   with Inline;

end toolkit.blog.serial_io ;
