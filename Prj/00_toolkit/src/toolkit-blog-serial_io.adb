package body toolkit.blog.serial_io is

   procedure Transmit( This : in out Serial_Io_Message ;
                       Payload : System.Storage_Elements.Storage_Array ;
                       Mtype : Storage_Element := 0 ) is
   begin
      Setup( This, Payload, Mtype ) ;
      --This.Transmission_Complete := false ;
   end Transmit ;

   procedure Receive( This : in out Serial_Io_Message ) is
   begin
      null ;
   end Receive;

   procedure Await_Transmission_Complete (This : in out Serial_Io_Message) is
   begin
      Suspend_Until_True (This.Transmission_Complete);
   end Await_Transmission_Complete;

   procedure Await_Reception_Complete (This : in out Serial_Io_Message) is
   begin
      Suspend_Until_True (This.Reception_Complete);
   end Await_Reception_Complete;


   procedure Note_Error (This : in out Serial_Io_Message; Condition : Error_Conditions)
   is
   begin
      This.Error_Status := This.Error_Status or Condition;
   end Note_Error;

   protected body Serial_Port is

      -------------------------
      -- Handle_Transmission --
      -------------------------

      procedure Handle_Transmission is
      begin
         null;
      end Handle_Transmission;

      ----------------------
      -- Handle_Reception --
      ----------------------

      procedure Handle_Reception is
      begin
         null ;
      end Handle_Reception;

      ---------
      -- ISR --
      ---------

      procedure ISR is
      begin
         null ;
      end ISR;

      ----------
      -- Send --
      ----------

      procedure Start_Sending (Msg : not null access Serial_Io_Message) is
      begin
         Outgoing_Msg := Msg;
         Next_Out := 1;

         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);
      end Start_Sending;

      -------------
      -- Receive --
      -------------

      procedure Start_Receiving (Msg : not null access Serial_Io_Message) is
      begin
         Incoming_Msg := Msg;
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