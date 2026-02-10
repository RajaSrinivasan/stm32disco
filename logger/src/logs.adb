with logs;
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
end logs;
