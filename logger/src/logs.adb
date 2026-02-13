with HAL;           use HAL;

with STM32.Device;  use STM32.Device;
with STM32.GPIO; use STM32.GPIO ;
with support.rtclsi ; use support.rtclsi ;

package body logs is
   protected body Message is
      entry Send( m : String ) when payloadlen = 0 is
      begin
         if m'Length <= MAX_LOGLINE_LENGTH
         then
            toSend (1..m'Length) := m ;
            payloadlen := m'length ;
         else
            toSend := m(1..MAX_LOGLINE_LENGTH) ;
            payloadlen := logs.MAX_LOGLINE_LENGTH ;
         end if ;
      end Send ;

      entry Next ( result : out LogLine ; resultlen : out Integer ) when payloadlen > 0 is
      begin
         result := toSend ;
         result( payloadlen+1 .. result'last ) := (others => ' ') ;
         resultlen := payloadlen ;
         payloadlen := 0 ;
      end Next ;

   end Message;

   TX_Pin : constant GPIO_Point := PB7;
   RX_Pin : constant GPIO_Point := PB6;

   procedure Initialize_UART_GPIO is
   begin
      Enable_Clock (USART_1);
      Enable_Clock (RX_Pin & TX_Pin);

      Configure_IO
        (RX_Pin & TX_Pin,
         (Mode           => Mode_AF,
          AF             => GPIO_AF_USART1_7,
          Resistors      => Pull_Up,
          AF_Speed       => Speed_50MHz,
          AF_Output_Type => Push_Pull));
   end Initialize_UART_GPIO;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize is
   begin
      Initialize_UART_GPIO;

      Disable (USART_1);

      Set_Baud_Rate    (USART_1, 115_200);
      Set_Mode         (USART_1, Tx_Rx_Mode);
      Set_Stop_Bits    (USART_1, Stopbits_1);
      Set_Word_Length  (USART_1, Word_Length_8);
      Set_Parity       (USART_1, No_Parity);
      Set_Flow_Control (USART_1, No_Flow_Control);

      Enable (USART_1);
   end Initialize;

   procedure Await_Send_Ready (This : USART) is
   begin
      loop
         exit when Tx_Ready (This);
      end loop;
   end Await_Send_Ready;

   procedure Put_Blocking (This : in out USART;  Data : UInt16) is
   begin
      Await_Send_Ready (This);
      Transmit (This, UInt9 (Data));
   end Put_Blocking;

   procedure Put_Line(This : in out USART; text : String ) is
      tstext : constant String := support.rtclsi.Get_Date & " " & support.rtclsi.Get_Time & "|" &
                                  text ;

   begin
      for c in tstext'range
      loop
         Put_Blocking (This, Character'Pos (tstext(c)));
      end loop ;
      Put_Blocking (This, Character'Pos (ASCII.CR) );
      Put_Blocking (This, Character'Pos (ASCII.LF) );
   end Put_Line ;

end logs;
