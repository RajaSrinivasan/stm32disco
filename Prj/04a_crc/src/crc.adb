with Interfaces ; use Interfaces ;
with System.Storage_Elements ; use System.Storage_Elements ;
with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;

with GNAT.Source_Info ; use GNAT.Source_Info ;

-- codemd: begin segment=toolkitwith caption="Application usage of the library"
with hex ;
with toolkit.led ;
pragma Elaborate( toolkit.led ) ;

with toolkit.services; 
pragma Elaborate( toolkit.services ) ;

with toolkit.rtclsi ;
with toolkit.logs ;
with toolkit.crc ;
--codemd: end

procedure Crc is
   myname : toolkit.logs.Source_Name_Type := "......" ;
   test : aliased constant  String := "The quick brown fox jumps over the lazy dog" ;

   wordbegin : Integer := test'First ;
   wordend : Integer := test'First ;

   crc_value : Unsigned_32 ;


begin
   toolkit.rtclsi.Set_Date (Year => 26, Month => 03, Day => 27 , Weekday => 5 ) ;
   toolkit.rtclsi.Set_Time (Hour => 17, Minute => 50 , Second => 0) ;

   Ada.Strings.Fixed.Move (Source => GNAT.Source_Info.Enclosing_Entity 
                          , Target => myname
                          , drop => Ada.Strings.Right 
                          , pad => '.' ) ;
   -- codemd: begin segment=toolkituse caption="Leveraging the toolkit"
   loop
      while wordend < test'Last and test(wordend) /= ' ' loop
         wordend := wordend + 1 ;
      end loop ;
      crc_value := toolkit.crc.Calculate( test(wordbegin)'Address 
                                        , wordend - wordbegin ) ;
      if wordend = test'Last then
         toolkit.logs.logger.Put_Line( test(wordbegin .. wordend) &
                                       " is: " & hex.Image(crc_value)
                                       , source => myname ) ; 
      else
         toolkit.logs.logger.Put_Line( test(wordbegin .. wordend - 1) & 
                                       " is: " & hex.Image(crc_value)
                                     , source => myname ) ; 
      end if ;

      if wordend >= test'Last then
         crc_value := toolkit.crc.Calculate( test(test'First)'Address 
                                           , test'Length ) ;
         toolkit.logs.logger.Put_Line ( "CRC(" & test & ") is: " 
                                         & hex.Image(crc_value) 
                                      , level => toolkit.logs.WARNING 
                                      , source => myname ) ; 
         wordbegin := test'First ;
      else
         wordbegin := wordend + 1 ;
      end if ;
      wordend := wordbegin ;
      delay 2.0 ;      
   end loop ;
   -- codemd: end
end Crc;
