
with STM32.USARTs ; use STM32.USARTs ;
package logs is

   MAX_LOGLINE_LENGTH : constant := 80 ;
   subtype LogLine is String(1..MAX_LOGLINE_LENGTH) ;
   protected Message is
      entry Send( m : String ) ;
      entry Next ( result : out LogLine ; resultlen : out Integer ) ;
   private
      toSend : String(1..MAX_LOGLINE_LENGTH) ;
      payloadlen : Integer := 0;
   end Message;



   procedure Initialize ;
   procedure Put_Line(This : in out USART; text : String );

end logs;
