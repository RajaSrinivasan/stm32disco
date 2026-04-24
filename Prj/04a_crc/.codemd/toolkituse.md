```{.ada .bg-beige #lst-patterns lst-cap="Leveraging the toolkit"}
File : crc.adb

0039 |    loop
0040 |       while wordend < test'Last and test(wordend) /= ' ' loop
0041 |          wordend := wordend + 1 ;
0042 |       end loop ;
0043 |       crc_value := toolkit.crc.Calculate( test(wordbegin)'Address , wordend - wordbegin ) ;
0044 |       if wordend = test'Last then
0045 |          toolkit.logs.logger.Put_Line( test(wordbegin .. wordend) &
0046 |                                        " is: " & hex.Image(crc_value)
0047 |                                        , source => myname ) ; 
0048 |       else
0049 |          toolkit.logs.logger.Put_Line( test(wordbegin .. wordend - 1) & 
0050 |                                        " is: " & hex.Image(crc_value)
0051 |                                      , source => myname ) ; 
0052 |       end if ;
0053 | 
0054 |       if wordend >= test'Last then
0055 |          crc_value := toolkit.crc.Calculate( test(test'First)'Address , test'Length ) ;
0056 |          toolkit.logs.logger.Put_Line ( "CRC(" & test & ") is: " & hex.Image(crc_value) 
0057 |                                       , level => toolkit.logs.WARNING 
0058 |                                       , source => myname ) ; 
0059 |          wordbegin := test'First ;
0060 |       else
0061 |          wordbegin := wordend + 1 ;
0062 |       end if ;
0063 |       wordend := wordbegin ;
0064 |       delay 2.0 ;      
0065 |    end loop ;
```
