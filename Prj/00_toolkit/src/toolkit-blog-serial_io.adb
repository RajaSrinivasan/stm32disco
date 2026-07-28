with HAL; use HAL ;
with STM32.Device; use STM32.Device;
with STM32.GPIO; use STM32.GPIO ;
with STM32.USARTs; use STM32.USARTs;
package body toolkit.blog.serial_io is

   procedure Initialize (Device : Peripheral_Descriptor) is
      Configuration : GPIO_Port_Configuration;
      Device_Pins   : constant GPIO_Points := Device.Rx_Pin & Device.Tx_Pin;
   begin
      Enable_Clock (Device_Pins);
      Enable_Clock (Device.Transceiver.all);
      Configuration :=
        (Mode           => Mode_AF,
         AF             => Device.Transceiver_AF,
         AF_Speed       => Speed_50MHz,
         AF_Output_Type => Push_Pull,
         Resistors      => Pull_Up);
      Configure_IO (Device_Pins, Configuration);
   end Initialize ;


   procedure Configure
     (Device    : access USART;
      Baud_Rate : Baud_Rates;
      Parity    : Parities := No_Parity;
      Data_Bits : Word_Lengths := Word_Length_8;
      End_Bits  : Stop_Bits := Stopbits_1;
      Control   : Flow_Control := No_Flow_Control)
   is
      --  this is a convenience procedure, but the convenience includes
      --  ensuring that the device is disabled and enabled at the appropriate
      --  points
   begin
      Device.Disable;

      Device.Set_Baud_Rate (Baud_Rate);
      Device.Set_Mode (Tx_Rx_Mode);
      Device.Set_Stop_Bits (End_Bits);
      Device.Set_Word_Length (Data_Bits);
      Device.Set_Parity (Parity);
      Device.Set_Flow_Control (Control);

      Device.Enable;
   end Configure;

   procedure Transmit( port : in out Serial_Port ;
                       Payload : System.Storage_Elements.Storage_Array ;
                       Mtype : Storage_Element ) is 
   begin
      Setup( Port.Outgoing_Message , Payload , Mtype ) ;
      Port.Start_Transmission ;      
   end Transmit;

   procedure Receive( port : in out Serial_Port ;
                      Payload : in out System.Storage_Elements.Storage_Array ;
                      payloadlen : out System.Storage_Elements.Storage_Count ) is
   begin
      null ;
   end Receive ;

   ----------------------------------
   -- Signal_Transmission_Complete --
   ----------------------------------

   procedure Signal_Transmission_Complete (This : in out Serial_Io_Message) is
   begin
      Set_True (This.Transmission_Complete);
   end Signal_Transmission_Complete;

   -------------------------------
   -- Signal_Reception_Complete --
   -------------------------------

   procedure Signal_Reception_Complete (This : in out Serial_Io_Message) is
   begin
      Set_True (This.Reception_Complete);
   end Signal_Reception_Complete;

   protected body Serial_Port is

      -------------------------
      -- Handle_Transmission --
      -------------------------

      procedure Handle_Transmission is
         done : boolean ;
         nextbyte : Storage_Element ;
      begin
         Next( Outgoing_Msg , nextbyte , done );
         if done
         then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
         end if ;
         Device.Transmit ( hal.UInt9(nextbyte) ) ;
      end Handle_Transmission;

      ----------------------
      -- Handle_Reception --
      ----------------------

      procedure Handle_Reception is
         Received_Byte : constant Storage_Element :=
           Storage_Element (Device.Current_Input);
         done : boolean ;
      begin
         Received( Incoming_Msg , Received_Byte , done );
         if done
         then
            -- reception complete
            loop
               --  wait for device to clear the status
               exit when not Device.Status (Read_Data_Register_Not_Empty);
            end loop;
            Device.Disable_Interrupts (Source => Received_Data_Not_Empty);
            Incoming_Msg.Signal_Reception_Complete;
         end if;
      end Handle_Reception;

      procedure Await_Reception_Complete  is
      begin
         Suspend_Until_True (Incoming_Msg.Reception_Complete);
      end Await_Reception_Complete;

      procedure ISR is
      begin
         --  check for data arrival
         if Device.Status (Read_Data_Register_Not_Empty)
           and then Device.Interrupt_Enabled (Received_Data_Not_Empty)
         then
            Detect_Errors (Is_Xmit_IRQ => False);
            Handle_Reception;
            Device.Clear_Status (Read_Data_Register_Not_Empty);
         end if;
         --  check for transmission ready
         if Device.Status (Transmission_Complete_Indicated)
           and then Device.Interrupt_Enabled (Transmission_Complete)
         then
            Detect_Errors (Is_Xmit_IRQ => True);
            Handle_Transmission;
            Device.Clear_Status (Transmission_Complete_Indicated);
         end if ;
      end ISR;

      -------------
      -- Receive --
      -------------
      procedure Transmit( Payload : System.Storage_Elements.Storage_Array ;
                          Mtype : Storage_Element := 0 ) is 
      begin
         Setup( Outgoing_Msg , Payload , Mtype ) ;
         Next_Out := 1;
         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);
      end Transmit ;

      procedure Await_Transmission_Complete is
      begin
         Suspend_Until_True (Outgoing_Msg.Transmission_Complete);
      end Await_Transmission_Complete;

      procedure Start_Receiving  is
      begin

         Incoming_Msg.Clear;

         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Received_Data_Not_Empty);

      end Start_Receiving;

      -------------------
      -- Detect_Errors --
      -------------------

      procedure Detect_Errors (Is_Xmit_IRQ : Boolean) is
      begin
         if Device.Status (Parity_Error_Indicated)
           and then Device.Interrupt_Enabled (Parity_Error)
         then
            Device.Clear_Status (Parity_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Parity_Error_Detected);
            else
               Incoming_Msg.Note_Error (Parity_Error_Detected);
            end if;
         end if;

         if Device.Status (Framing_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (Framing_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Frame_Error_Detected);
            else
               Incoming_Msg.Note_Error (Frame_Error_Detected);
            end if;
         end if;

         if Device.Status (USART_Noise_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (USART_Noise_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Noise_Error_Detected);
            else
               Incoming_Msg.Note_Error (Noise_Error_Detected);
            end if;
         end if;

         if Device.Status (Overrun_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (Overrun_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Overrun_Error_Detected);
            else
               Incoming_Msg.Note_Error (Overrun_Error_Detected);
            end if;
         end if;
      end Detect_Errors;

   end Serial_Port;
end toolkit.blog.serial_io ;