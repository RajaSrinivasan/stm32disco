with System.Storage_Elements ; use System.Storage_Elements;

with HAL; use HAL;
with STM32.Device; use STM32.Device;

package body Serial_IO.Binary is


   procedure Send (This : in out Serial_Port; Msg : not null access Buffer) is
   begin
      This.Start_Sending (Msg);
   end Send;



   protected body Serial_Port is

      -------------------------
      -- Handle_Transmission --
      -------------------------

      procedure Handle_Transmission is
         Next_Out : Storage_Element ;
         Empty : Boolean ;
      begin
         Outgoing_Msg.Get( Next_Out , Empty ) ;
         If Empty
         then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
         else
            Device.Transmit (HAL.Uint9(Next_Out));
         end if ;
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


      procedure Start_Sending (Msg : not null access Buffer) is
      begin
         --if Length( Outgoing_Msg ) > 0
         --then
         --   Outgoing_Msg.Await_Transmission_Complete ;
         --end if ;
         Set( Outgoing_Msg , Msg.all );

         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);

      end Start_Sending;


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

end Serial_IO.Binary ;
