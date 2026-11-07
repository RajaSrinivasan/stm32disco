```{.ada .bg-beige #lst-patterns lst-cap="Periodically send the time to the micro"}
File : leanlight.adb

0092 |    begin
0093 |       Gnat.Calendar.Split( now , Year, Month 
0094 |                          , Day , Hour, Minute, Second, Sub_Second ) ;
0095 |       Status := getset.SetTimestamp( 
0096 |                buffer(buffer'first)'Address , Int(buffer'Length) ,
0097 |                Int(Year) , Int(Month) , Int(Day) , 
0098 |                Int(Hour) , Int(Minute) , Int(Second)) ;
0099 |      if Status <= 0 then
0100 |         Put_Line("Error packing Timestamp");
0101 |         return ;
0102 |       end if ;
0103 |       Put_Line("Timestamp Packed length " & Status'Image) ;
0104 |       mypkt.Set( buffer(1..Storage_Count(Status)) , pkts.Msg_DateTime ) ;
0105 |       services.OutPacket.Send (mypkt ) ;
0106 |       Put_Line("Timestamp Packet Sent") ;
0107 |    end Send_Time ;
```
