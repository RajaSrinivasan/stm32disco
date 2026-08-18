```{.ada .bg-beige #lst-patterns lst-cap="Message Receivers"}
File : toolkit-datalogs.adb

0083 |       loop
0084 |          Incoming.Clear;
0085 |          Serial_Io.Binary.Receive( DataLogCom , Incoming'access);
0086 |          Incoming.Await_Reception_Complete;
0087 |          mt := Incoming.Content( Integer(toolkit.messages.TYPE_IDX) );
0088 |          mlen := Incoming.Content( Integer(toolkit.messages.LEN_IDX) );
0089 |          toolkit.logs.logger.Put_Line
0090 |                     ("Message Type : " & hex.Image(Unsigned_8(mt)) & " Length " & hex.Image(Unsigned_8(mlen)) , source => myname);
0091 |       end loop;
```
