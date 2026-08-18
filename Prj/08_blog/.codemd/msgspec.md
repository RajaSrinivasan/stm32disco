```{.ada .bg-beige #lst-patterns lst-cap="Specification for messages"}
File : toolkit-messages.ads

0010 |    -- Application message types should be chosen not to clash with
0011 |    -- standard message types - identified as #8x#
0012 |    subtype Message_Type is Storage_Element ;
0013 |    Msg_Sync : constant Message_Type      := 16#80# ;
0014 |    Msg_DateTime : constant Message_Type  := 16#81# ;
0015 |    
0016 |    subtype Special_Bytes is Storage_Element ;
0017 |    packet_begin : constant Special_Bytes := 16#55# ;
0018 |    packet_escape : constant Special_Bytes := 16#aa# ; -- future
0019 |    packet_end : constant Special_Bytes := 16#00# ;    -- future
0020 | 
0021 |    -- Payload is nanoprotobuf encoded payload.
0022 |    -- Checksum follows the Payload
0023 | 
0024 |    -- +-------------+
0025 |    -- |     #55#    |     <- Implicitly transmitted
0026 |    -- |    MTYPE    |
0027 |    -- |   LENGTH    |     <- No overheads. Payload only
0028 |    -- |   PAYLOAD   |     <- Begin Checksum calc here
0029 |    -- |     ..      |
0030 |    -- |     ..      |     <- End of Checksum calc
0031 |    -- |   CHECKSUM  |
0032 |    -- +-------------+
0033 | 
0034 |    TYPE_IDX : constant Storage_Offset := 1;
0035 |    LEN_IDX : constant Storage_Offset := 2;
0036 |    PAYLOAD_IDX : constant Storage_Offset := 3 ;
```
