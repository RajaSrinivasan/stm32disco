```{.ada .bg-beige #lst-patterns lst-cap="SignletonOutgoing port"}
File : services.ads

0024 |    protected OutPacket is
0025 |       Entry Send( outp : in out pkts.Packet );
0026 |       procedure Init  ;
0027 |    private
0028 |       outpkt : pkts.Packet ;
0029 |       send_in_progress : boolean := false ;
0030 |    end OutPacket ;
```
