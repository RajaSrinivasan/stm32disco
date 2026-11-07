```{.ada .bg-beige #lst-patterns lst-cap="Data reception on supervisory"}
File : services.ads

0034 |    -- The design calls for this task being the driver for packet reception
0035 |    -- handling each character. It does not have any knowledge of the packet
0036 |    -- structure and simply utilizes the InPacket to handle the packetizing
0037 |    task Receiver is
0038 |       Entry StartReceiving ;
0039 |    end Receiver ;
```
