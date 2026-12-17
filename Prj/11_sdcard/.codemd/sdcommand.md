```{.ada .bg-beige #lst-patterns lst-cap="Send an SD command frame in SPI mode"}
File : sd_spi.adb

0135 |    function Send_Command (This : in out SD_Card; Cmd : UInt8; Arg : UInt32) return UInt8 is
0136 |       Frame : UInt8_Array (1 .. 6);
0137 |       R1    : UInt8;
0138 |    begin
0139 |       Frame (1) := 16#40# or Cmd;
0140 |       Frame (2) := UInt8 (Shift_Right (Arg, 24));
0141 |       Frame (3) := UInt8 (Shift_Right (Arg, 16) and 16#FF#);
0142 |       Frame (4) := UInt8 (Shift_Right (Arg, 8) and 16#FF#);
0143 |       Frame (5) := UInt8 (Arg and 16#FF#);
0144 |       Frame (6) := CRC7 (Frame (1 .. 5));
0145 | 
0146 |       toolkit.spi.Select_Device(This.Chip_Select.all);
0147 |       Dummy_Clocks (1);
0148 |       for I in Frame'Range loop
0149 |          declare
0150 |             Ignored : constant UInt8 := Transfer (Frame (I));
0151 |             pragma Unreferenced (Ignored);
0152 |          begin
0153 |             null;
0154 |          end;
0155 |       end loop;
0156 | 
0157 |       for Try in 1 .. 64 loop
0158 |          R1 := Transfer (16#FF#);
0159 |          if (R1 and 16#80#) = 0 then
0160 |             return R1;
0161 |          end if;
0162 |       end loop;
0163 | 
0164 |       return 16#FF#;
0165 |    end Send_Command;
```
