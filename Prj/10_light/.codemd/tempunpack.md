```{.ada .bg-beige #lst-patterns lst-cap="Unpack the nanoprotobuf buffer and extract the temperature"}
File : light.adb

0049 |    procedure Packet_Body is
0050 |       Status : Int;
0051 |       yy , mm , dd , hh , min , ss  : Int ;
0052 |       ch0, ch1 : Unsigned_32 ;
0053 |       lux, luxir : Interfaces.C.double ;
0054 |       now : constant Ada.Calendar.Time := Ada.Calendar.Clock ;
0055 |    begin
0056 |       buffer(1) := mtype ;
0057 |       buffer(2) := packetlen ;
0058 |       pktlen := 2 ;
0059 |       for numbytes in 1..Integer(packetlen)
0060 |       loop
0061 |          Byte_Io.Read( ttybytesF , byte );
0062 |          pktlen := pktlen + 1 ;
0063 |          buffer(pktlen) := byte ;
0064 |          Put(hex.Image(Unsigned_8(byte))) ;
0065 |       end loop ;
0066 |       Put(" Checksum : "); Put(hex.Image(Unsigned_8(byte))) ; Put(" "); Put_Line(">");
0067 |       status := getset.GetLight (buffer(3)'Address , Int(pktlen-3) , 
0068 |                                    ch0 , ch1 , lux , luxir );
```
