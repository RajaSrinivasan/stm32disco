```{.ada .bg-beige #lst-patterns lst-cap="Main loop repeating for ever"}
File : crc.adb

0034 |    loop
0035 |       support.logs.Put( support.rtclsi.Get_Time & " ") ;
0036 |       while wordend < test'Last and test(wordend) /= ' ' loop
0037 |          wordend := wordend + 1 ;
0038 |       end loop ;
0039 | 
0040 |       if wordend = test'Last then
0041 |          support.logs.Put( "CRC: " & test(wordbegin .. wordend) & " is: " );
0042 |       else
0043 |          support.logs.Put( "CRC: " & test(wordbegin .. wordend - 1) & " is: " );
0044 |       end if ;
0045 | 
0046 |       crc_value := support.crc.Calculate( test(wordbegin)'Address , Storage_Offset(wordend - wordbegin ) ) ;
0047 |       support.logs.Put_Line( hex.Image( crc_value ) ) ;
0048 | 
0049 |       if wordend >= test'Last then
0050 |          wordbegin := test'First ;
0051 |       else
0052 |          wordbegin := wordend + 1 ;
0053 |       end if ;
0054 |       wordend := wordbegin ;
0055 |       delay 2.0 ;      
0056 |    end loop ;
```
