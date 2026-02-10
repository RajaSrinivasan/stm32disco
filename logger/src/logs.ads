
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

end logs;
