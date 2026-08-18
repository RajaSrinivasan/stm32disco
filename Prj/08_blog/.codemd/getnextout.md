```{.ada .bg-beige #lst-patterns lst-cap="Determine the next byte to send out"}
File : toolkit-messages.adb

0096 |       If This.Next_Out = 0
0097 |       then
0098 |          Next_Out := packet_begin ;
0099 |          This.Next_Out := 1 ;
0100 |          empty := false ;
0101 |          return ;
0102 |       end if ;
0103 |       If This.Next_Out <= This.Stored
0104 |       then
0105 |          Next_Out := This.Storage( This.Next_Out );
0106 |          This.Next_Out := @ + 1 ;
0107 |          Empty := false ;
0108 |       else
0109 |          Next_Out := packet_end ;
0110 |          empty := true ;
0111 |       end if ;
```
