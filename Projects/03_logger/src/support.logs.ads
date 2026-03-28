with STM32.GPIO ; use STM32.GPIO ;
with STM32.USARTs ; use STM32.USARTs ;

package support.logs is

   MAX_LOGLINE_LENGTH : constant := 80 ;
   subtype LogLine is String(1..MAX_LOGLINE_LENGTH) ;

   TX_Pin : constant GPIO_Point := PB7;
   RX_Pin : constant GPIO_Point := PB6;

   protected Log is
      entry Send( m : String ) ;
      entry Next ( result : out LogLine ; resultlen : out Integer ) ;
   private
      toSend : String(1..MAX_LOGLINE_LENGTH) ;
      payloadlen : Integer := 0;
   end Log ;



   procedure Initialize ;
   procedure Put_Line(This : in out USART; text : String );


   pragma Elaborate_Body(support.logs) ;
   procedure Log ( Message : in String ) ;
end support.logs ;
