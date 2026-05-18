with HAL; use HAL ;
with STM32.Device; use STM32.Device;
package body toolkit.blog.serial_io is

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
         Device.Transmit ( hal.UInt9(Outgoing_Msg.Data(Outgoing_Msg.Next_Idx))) ;
         Outgoing_Msg.Next_Idx := Outgoing_Msg.Next_Idx + 1;
         --  end if;
         if Outgoing_Msg.Next_Idx > Outgoing_Msg.Length then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
         end if;
      end Handle_Transmission;

      ----------------------
      -- Handle_Reception --
      ----------------------

      procedure Handle_Reception is
      begin
         null ;
      end Handle_Reception;


      procedure ISR is
      begin
         --  --  check for data arrival
         --  if Device.Status (Read_Data_Register_Not_Empty)
         --    and then Device.Interrupt_Enabled (Received_Data_Not_Empty)
         --  then
         --     Detect_Errors (Is_Xmit_IRQ => False);
         --     Handle_Reception;
         --     Device.Clear_Status (Read_Data_Register_Not_Empty);
         --  end if;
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

      procedure Start_Receiving (Msg : not null access Serial_Io_Message) is
      begin
         --  Incoming_Msg := Msg;
         --  Incoming_Msg.Clear;

         --  Device.Enable_Interrupts (Parity_Error);
         --  Device.Enable_Interrupts (Error);
         --  Device.Enable_Interrupts (Received_Data_Not_Empty);
         null ;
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