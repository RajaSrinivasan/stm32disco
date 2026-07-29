
with System.Storage_Elements ; use System.Storage_Elements ;
with STM32.Device; use STM32.Device;
with HAL; use HAL ;

with Serial_Io; use Serial_IO;

package body toolkit.datalogs is

   procedure Send (This : in out Serial_Port; Msg : not null access Buffer ) is
   begin
      This.Start_Sending (Msg) ;
   end Send ;

   protected body Serial_Port is
      procedure Start_Sending (Msg : not null access Buffer) Is 
      begin
         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);
      end Start_Sending;

      procedure Handle_Transmission is
         nxt : Storage_Element ;
         empty : Boolean ;
      begin
         Get( Outgoing_Msg.all , nxt , empty ) ;
         if empty then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
            Outgoing_Msg := null ;
            return ;
         end if;
         Device.Transmit ( hal.UInt9(nxt) );
      end Handle_Transmission;

      procedure ISR is
      begin
         --  check for transmission ready
         if Device.Status (Transmission_Complete_Indicated)
           and then Device.Interrupt_Enabled (Transmission_Complete)
         then
            Detect_Errors (Is_Xmit_IRQ => True);
            Handle_Transmission;
            Device.Clear_Status (Transmission_Complete_Indicated);
         end if;
      end ISR;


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

end toolkit.datalogs;