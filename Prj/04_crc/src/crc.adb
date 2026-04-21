with Interfaces ; use Interfaces ;
with System.Storage_Elements ; use System.Storage_Elements ;
with hex ;
with support.rtclsi ;

with support.led ; use support.led;
pragma Elaborate(support.led) ;

with support.cli ;
with cmd ;
pragma Elaborate(support.cli) ;

with support.logs ;
pragma Elaborate(support.logs) ;

with support.crc ;
pragma Elaborate(support.crc) ;

with support.services ;
pragma Elaborate(support.services) ;

procedure Crc is
   test : aliased constant  String := "The quick brown fox jumps over the lazy dog" ;

   wordbegin : Integer := test'First ;
   wordend : Integer := test'First ;

   crc_value : Unsigned_32 ;

begin
   support.rtclsi.Set_Date (Year => 26, Month => 03, Day => 27 , Weekday => 5 ) ;
   support.rtclsi.Set_Time (Hour => 17, Minute => 50 , Second => 0) ;
   -- codemd: begin segment=crcmain caption="Main loop repeating for ever"
   loop
      support.logs.Put( support.rtclsi.Get_Time & " ") ;
      while wordend < test'Last and test(wordend) /= ' ' loop
         wordend := wordend + 1 ;
      end loop ;

      if wordend = test'Last then
         support.logs.Put( "CRC: " & test(wordbegin .. wordend) & " is: " );
      else
         support.logs.Put( "CRC: " & test(wordbegin .. wordend - 1) & " is: " );
      end if ;

      crc_value := support.crc.Calculate( test(wordbegin)'Address , Storage_Offset(wordend - wordbegin ) ) ;
      support.logs.Put_Line( hex.Image( crc_value ) ) ;

      if wordend >= test'Last then
         wordbegin := test'First ;
      else
         wordbegin := wordend + 1 ;
      end if ;
      wordend := wordbegin ;
      delay 2.0 ;      
   end loop ;
   -- codemd: end
   
end Crc;
