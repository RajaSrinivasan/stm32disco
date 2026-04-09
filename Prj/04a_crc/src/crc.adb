with Interfaces ; use Interfaces ;
with System.Storage_Elements ; use System.Storage_Elements ;
with GNAT.Source_Info ; use GNAT.Source_Info ;

with hex ;
with toolkit.led ;
pragma Elaborate( toolkit.led ) ;

with toolkit.services; 
pragma Elaborate( toolkit.services ) ;

with toolkit.rtclsi ;
with toolkit.logs ;
with toolkit.crc ;


procedure Crc is
   myname : constant String := "......" ;
   test : aliased constant  String := "The quick brown fox jumps over the lazy dog" ;

   wordbegin : Integer := test'First ;
   wordend : Integer := test'First ;

   crc_value : Unsigned_32 ;


begin
   toolkit.rtclsi.Set_Date (Year => 26, Month => 03, Day => 27 , Weekday => 5 ) ;
   toolkit.rtclsi.Set_Time (Hour => 17, Minute => 50 , Second => 0) ;
   --toolkit.logs.Put_Line(  toolkit.rtclsi.Get_Date & " " & toolkit.rtclsi.Get_Time );

   loop

      while wordend < test'Last and test(wordend) /= ' ' loop
         wordend := wordend + 1 ;
      end loop ;
      crc_value := toolkit.crc.Calculate( test(wordbegin)'Address , wordend - wordbegin ) ;
      if wordend = test'Last then
         --toolkit.logs.Put_Line ( test(wordbegin .. wordend) & " is: " & hex.Image(crc_value)); 
         toolkit.logs.logger.Put_Line( test(wordbegin .. wordend) & " is: " & hex.Image(crc_value)); 
      else
         --toolkit.logs.Put_Line( test(wordbegin .. wordend - 1) & " is: " & hex.Image(crc_value) );
         toolkit.logs.logger.Put_Line( test(wordbegin .. wordend - 1) & " is: " & hex.Image(crc_value)); 
      end if ;

      if wordend >= test'Last then
         crc_value := toolkit.crc.Calculate( test(test'First)'Address , test'Length ) ;
         toolkit.logs.logger.Put_Line ( test & " is: " & hex.Image(crc_value) );
         wordbegin := test'First ;
      else
         wordbegin := wordend + 1 ;
      end if ;
      wordend := wordbegin ;
      delay 2.0 ;      
   end loop ;
end Crc;
