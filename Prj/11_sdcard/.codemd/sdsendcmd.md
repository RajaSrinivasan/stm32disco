```{.ada .bg-beige #lst-patterns lst-cap="Send an SD command frame in SPI mode"}
File : sd_spi.adb

0137 |    function Send_Command (This : in out SD_Card; Cmd : UInt8; Arg : UInt32) return UInt8 is
0138 |       Frame : UInt8_Array (1 .. 6);
0139 |       R1    : UInt8;
0140 |    begin
0141 |       Frame (1) := 16#40# or Cmd;
0142 |       Frame (2) := UInt8 (Shift_Right (Arg, 24));
0143 |       Frame (3) := UInt8 (Shift_Right (Arg, 16) and 16#FF#);
0144 |       Frame (4) := UInt8 (Shift_Right (Arg, 8) and 16#FF#);
0145 |       Frame (5) := UInt8 (Arg and 16#FF#);
0146 |       Frame (6) := CRC7 (Frame (1 .. 5));
0147 | 
0148 |       toolkit.spi.Select_Device(This.Chip_Select.all);
0149 |       Dummy_Clocks (1);
0150 |       for I in Frame'Range loop
0151 |          declare
0152 |             Ignored : constant UInt8 := Transfer (Frame (I));
0153 |             pragma Unreferenced (Ignored);
0154 |          begin
0155 |             null;
0156 |          end;
0157 |       end loop;
0158 | 
0159 |       for Try in 1 .. 64 loop
0160 |          R1 := Transfer (16#FF#);
0161 |          if (R1 and 16#80#) = 0 then
0162 |             return R1;
0163 |          end if;
0164 |       end loop;
0165 | 
0166 |       return 16#FF#;
0167 |    end Send_Command;
```
