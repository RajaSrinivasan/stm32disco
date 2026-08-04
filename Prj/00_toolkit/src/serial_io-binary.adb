with System.Storage_Elements ; use System.Storage_Elements;

with HAL; use HAL;
with STM32.Device; use STM32.Device;

with stm32.board ; use stm32.board ;
with toolkit.LED ;
package body Serial_IO.Binary is

   procedure Initialize (This : in out Serial_Port) is
   begin
      null ;
   end Initialize ;

   procedure Send (This : in out Serial_Port; Msg : not null access Buffer) is
   begin
      This.Start_Sending (Msg);
   end Send;



   protected body Serial_Port is

      procedure Handle_Transmission is
         Next_Out : Storage_Element ;
         Empty : Boolean ;
      begin
         Outgoing_Msg.Get( Next_Out , Empty ) ;
         If Empty
         then
            Device.Disable_Interrupts (Source => Transmission_Complete);
            Outgoing_Msg.Signal_Transmission_Complete;
            Outgoing_Msg := null ;
         else
            Device.Transmit (UInt9(Next_Out)) ;
         end if ;
      end Handle_Transmission;


      procedure ISR is
         Xmit_Done : constant Boolean :=
               Device.Status (Transmission_Complete_Indicated)
                  and then Device.Interrupt_Enabled (Transmission_Complete);
      begin
         Detect_Errors (Is_Xmit_IRQ => Xmit_Done);
         if Xmit_Done then
            Device.Clear_Status (Transmission_Complete_Indicated);
            Handle_Transmission;
         end if;
      end ISR;


      procedure Start_Sending (Msg : not null access Buffer) is
      begin

         Outgoing_Msg := Msg ;
         Device.Enable_Interrupts (Parity_Error);
         Device.Enable_Interrupts (Error);
         Device.Enable_Interrupts (Transmission_Complete);
         Handle_Transmission ;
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
