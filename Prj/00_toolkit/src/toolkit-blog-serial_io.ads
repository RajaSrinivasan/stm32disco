with Ada.Interrupts;  use Ada.Interrupts;
with Ada.Interrupts.Names; use Ada.Interrupts.Names;
with System;          use System;
with stm32; use stm32 ;
with STM32.Device; use STM32.Device;
with stm32.GPIO; use STM32.GPIO ;

with stm32.usarts ; use stm32.usarts;
with stm32_svd.usart; use stm32_svd.usart ;
package toolkit.blog.serial_io is


    type Serial_Io_Message is new BinaryMessage with 
    record
      Reception_Complete    : Suspension_Object;
      Transmission_Complete : Suspension_Object;
    end record ; 

    -- Suitable GPIO Pins for this PA9, PA10
   binlogpin_xmit : STM32.GPIO.GPIO_Point renames stm32.Device.PA9 ;
   binlogpin_recv : STM32.GPIO.GPIO_Point renames stm32.Device.PA10 ;
   type Peripheral_Descriptor is record
      Transceiver    : not null access USART;
      Transceiver_AF : GPIO_Alternate_Function;
      Tx_Pin         : GPIO_Point;
      Rx_Pin         : GPIO_Point;
   end record;

   Peripheral : constant Peripheral_Descriptor :=
      (Transceiver    => USART_1'Access,
      Transceiver_AF => GPIO_AF_USART1_7,
      Tx_Pin         => binlogpin_xmit ,
      Rx_Pin         => binlogpin_recv );

   procedure Initialize (Device : Serial_Io.Peripheral_Descriptor);
   procedure Configure
     (Device    : access USART;
      Baud_Rate : Baud_Rates;
      Parity    : Parities := No_Parity;
      Data_Bits : Word_Lengths := Word_Length_8;
      End_Bits  : Stop_Bits := Stopbits_1;
      Control   : Flow_Control := No_Flow_Control);

   type Serial_Port
     (Device       : not null access USART;
      IRQ          : Interrupt_ID;
      IRQ_Priority : Interrupt_Priority)
   is
     limited private;

   -- Initiate transmission of the payload. Payload is nanoprotobuf encoded.
   -- Wait for the Transmission_Complete before transmitting another message
   -- Attempts to Transmit will fail
   procedure Transmit( port : in out Serial_Port ;
                       Mtype : Message_Type ;
                       Payload : System.Storage_Elements.Storage_Array ) ;

   -- Receive (Retrieve) the received message
   -- Wait for Reception_Complete before receiving the message.
   -- Received message is nanoprotobuf encoded.
   -- Failure otherwise
   procedure Receive( port : in out Serial_Port ;
                      mtype : out Message_Type ;
                      Payload : in out System.Storage_Elements.Storage_Array ;
                      payloadlen : out System.Storage_Elements.Storage_Count );

   COM_Bin : Serial_Port
      (Device       => USART_1'Access,
       IRQ          => USART1_Interrupt,
       IRQ_Priority => Interrupt_Priority'Last) ;

private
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

      procedure Start_Transmission
      with Inline;

      procedure Start_Reception
      with Inline;
      
      procedure Detect_Errors (Is_Xmit_IRQ : Boolean)
      with Inline;

      procedure ISR
      with Attach_Handler => IRQ;

   end Serial_Port;



end toolkit.blog.serial_io ;
