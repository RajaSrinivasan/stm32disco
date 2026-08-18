```{.ada .bg-beige #lst-patterns lst-cap="Message Sender"}
File : toolkit-datalogs.adb

0066 |       loop
0067 |          Logger.Get (nxtmsg);
0068 |          toolkit.messages.Set( Outgoing , nxtmsg.all );
0069 |          Serial_Io.Binary.Send(DataLogCom , Outgoing'unchecked_access ) ;
0070 |          Outgoing.Await_Transmission_Complete ;
0071 |       end loop;
```
