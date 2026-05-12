with Ada.Interrupts;  use Ada.Interrupts;
with System;          use System;
with Serial_IO;                    use Serial_IO;
package toolkit.blog.serial_io is

   type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
   is
     limited private;

    type Serial_Io_Message is new Message with 
    record
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
      Error_Status          : Error_Conditions := No_Error_Detected;
    end record ; 

   procedure Transmit( This : in out Serial_Io_Message ;
                       Payload : System.Storage_Elements.Storage_Array ;
                       Mtype : Unsigned_8 := 0 ) ;

   procedure Receive( This : in out Serial_Io_Message ) ; 

   procedure Await_Transmission_Complete (This : in out Serial_Io_Message) with Inline;
   --  Used for non-blocking output, to wait until the last char has been sent.

   procedure Await_Reception_Complete (This : in out Serial_Io_Message) with Inline;
   --  Used for non-blocking input, to wait until the last char has been
   --  received (end of message recognized)
end toolkit.blog.serial_io ;
