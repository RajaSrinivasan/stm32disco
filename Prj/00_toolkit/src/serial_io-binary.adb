with System.Storage_Elements; use System.Storage_Elements;

with HAL;          use HAL;
with STM32.Device; use STM32.Device;
with stm32.gpio ; use stm32.gpio ;
with stm32.board; use stm32.board;
with toolkit.LED;

package body Serial_IO.Binary is
   pragma SPARK_Mode (Off);

   procedure Initialize (This : in out Serial_Port) is
   begin
      null;
   end Initialize;

   procedure Send (This : in out Serial_Port; Msg : not null access Buffer) is
   begin
      This.Start_Sending (Msg);
   end Send;

   procedure Receive (This : in out Serial_Port; Msg : not null access Buffer)
   is
   begin
      This.Start_Receiving (Msg);
   end Receive;

   protected body Serial_Port is
      -- codemd: begin segment=handlexmit caption="Character Transmission"
      procedure Handle_Transmission is
         Next_Out : Storage_Element;
         Empty    : Boolean;
      begin
         Outgoing_Msg.Get (Next_Out, Empty);
         if Empty then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
            Outgoing_Msg := null;
         else
            Device.Transmit (UInt9 (Next_Out));
         end if;
      end Handle_Transmission;
      -- codemd: end

      -- codemd: begin segment=handlerecv caption="Character Reception"
      procedure Handle_Reception is
         Received_Byte : constant Storage_Element :=
           Storage_Element (Device.Current_Input);
      begin
         Incoming_Msg.Append (Received_Byte);
         if Incoming_Msg.PacketComplete then
            loop
               --  wait for device to clear the status
               exit when not Device.Status (Read_Data_Register_Not_Empty);
            end loop;
            Device.Disable_Interrupts (Source => Received_Data_Not_Empty);
            Incoming_Msg.Signal_Reception_Complete;
            Incoming_Msg := null;
         end if;
         pragma Debug(stm32.gpio.Toggle(stm32.board.BLUE_LED));
      end Handle_Reception;
      -- codemd: end

      procedure ISR is
         Xmit_Done : constant Boolean :=
           Device.Status (Transmission_Complete_Indicated)
           and then Device.Interrupt_Enabled (Transmission_Complete);
      begin
         --  check for data arrival
         if Device.Status (Read_Data_Register_Not_Empty)
           and then Device.Interrupt_Enabled (Received_Data_Not_Empty)
         then
            Detect_Errors (Is_Xmit_IRQ => False);
            Handle_Reception;
            Device.Clear_Status (Read_Data_Register_Not_Empty);
         end if;
         if Xmit_Done then
            Detect_Errors (Is_Xmit_IRQ => true);
            Device.Clear_Status (Transmission_Complete_Indicated);
            Handle_Transmission;
         end if;
      end ISR;

      -- codemd: begin segment=startsend caption="Initiating packet transmission"
      procedure Start_Sending (Msg : not null access Buffer) is
      begin
         Outgoing_Msg := Msg;
         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);
         Handle_Transmission;
      end Start_Sending;
      -- codemd: end

      procedure Start_Receiving (Msg : not null access Buffer) is
      begin
         Incoming_Msg := Msg;
         Incoming_Msg.Clear;
         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Received_Data_Not_Empty);
      end Start_Receiving;

      procedure Detect_Errors (Is_Xmit_IRQ : Boolean) is
      begin
         if Device.Status (Parity_Error_Indicated)
           and then Device.Interrupt_Enabled (Parity_Error)
         then
            Device.Clear_Status (Parity_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Parity_Error_Detected);
            end if;
         end if;

         if Device.Status (Framing_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (Framing_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Frame_Error_Detected);
            end if;
         end if;

         if Device.Status (USART_Noise_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (USART_Noise_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Noise_Error_Detected);
            end if;
         end if;

         if Device.Status (Overrun_Error_Indicated)
           and then Device.Interrupt_Enabled (Error)
         then
            Device.Clear_Status (Overrun_Error_Indicated);
            if Is_Xmit_IRQ then
               Outgoing_Msg.Note_Error (Overrun_Error_Detected);
            end if;
         end if;
      end Detect_Errors;

   end Serial_Port;

end Serial_IO.Binary;
