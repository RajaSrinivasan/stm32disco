```{.ada .bg-beige #lst-patterns lst-cap="Packet reception"}
File : services.adb

0022 |    protected body InPacket is
0023 | 
0024 |       procedure Init is
0025 |       begin
0026 |          inpkt.Clear ;
0027 |          message_received := false ;
0028 |       end Init ;
0029 |       -- Byte handling - detecting packet boundaries and allow
0030 |       -- the client to retrieve the packet.   
0031 |       procedure Gotc( c : Storage_Element ) is
0032 |       begin
0033 |          inpkt.Append( c );
0034 |          if inpkt.Status = pkts.Received or inpkt.Status = pkts.ChecksumError
0035 |          then
0036 |             message_received := true ;
0037 |          end if ;
0038 |       end Gotc ;
0039 |       -- the caller waits till the message is received
0040 |       Entry Get( inp : in out pkts.Packet ) when message_received is
0041 |       begin
0042 |          pragma Debug(Put_Line("Retrieving")) ;
0043 |          inp.Set(inpkt) ;
0044 |          inpkt.Clear ;
0045 |          message_received := false ;
0046 |       end Get ;
0047 | 
0048 |    end InPacket ;
```
