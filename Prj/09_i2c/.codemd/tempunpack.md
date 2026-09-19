```{.ada .bg-beige #lst-patterns lst-cap="Unpack the nanoprotobuf buffer and extract the temperature"}
File : capture.adb

0042 |    procedure Packet_Body is
0043 |       Status : Int;
0044 |       yy , mm , dd , hh , min , ss  : Int ;
0045 |       value : Interfaces.C.double ;
0046 |    begin
0047 |       buffer(1) := mtype ;
0048 |       buffer(2) := packetlen ;
0049 |       pktlen := 2 ;
0050 |       for numbytes in 1..Integer(packetlen)
0051 |       loop
0052 |          Byte_Io.Read( ttybytesF , byte );
0053 |          pktlen := pktlen + 1 ;
0054 |          buffer(pktlen) := byte ;
0055 |          Put(hex.Image(Unsigned_8(byte))) ;
0056 |       end loop ;
0057 |       Put(" Checksum : "); Put(hex.Image(Unsigned_8(byte))) ; Put(" "); Put_Line(">");
0058 |       status := getset.GetTemperature (buffer(3)'Address , Int(pktlen-3) , 
0059 |                                        yy , mm , dd , hh , min , ss , value);
```
