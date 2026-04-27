```{.ada .bg-beige #lst-patterns lst-cap="Leveraging the toolkit"}
File : crc.adb

0039 |    loop
0040 |       while wordend < test'Last and test(wordend) /= ' ' loop
0041 |          wordend := wordend + 1 ;
0042 |       end loop ;
0043 |       crc_value := toolkit.crc.Calculate( test(wordbegin)'Address 
0044 |                                         , wordend - wordbegin ) ;
0045 |       if wordend = test'Last then
0046 |          toolkit.logs.logger.Put_Line( test(wordbegin .. wordend) &
0047 |                                        " is: " & hex.Image(crc_value)
0048 |                                        , source => myname ) ; 
0049 |       else
0050 |          toolkit.logs.logger.Put_Line( test(wordbegin .. wordend - 1) & 
0051 |                                        " is: " & hex.Image(crc_value)
0052 |                                      , source => myname ) ; 
0053 |       end if ;
0054 | 
0055 |       if wordend >= test'Last then
0056 |          crc_value := toolkit.crc.Calculate( test(test'First)'Address 
0057 |                                            , test'Length ) ;
0058 |          toolkit.logs.logger.Put_Line ( "CRC(" & test & ") is: " 
0059 |                                          & hex.Image(crc_value) 
0060 |                                       , level => toolkit.logs.WARNING 
0061 |                                       , source => myname ) ; 
0062 |          wordbegin := test'First ;
0063 |       else
0064 |          wordbegin := wordend + 1 ;
0065 |       end if ;
0066 |       wordend := wordbegin ;
0067 |       delay 2.0 ;      
0068 |    end loop ;
```
