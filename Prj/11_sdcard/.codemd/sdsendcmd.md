```{.ada .bg-beige #lst-patterns lst-cap="Send an SD command frame in SPI mode"}
File : sd_spi.adb

0148 |    function Send_Command (This : in out SD_Card; 
0149 |                           Cmd : UInt8; 
0150 |                           Arg : UInt32) 
0151 |                           return UInt8 is
0152 |       Frame : UInt8_Array (1 .. 6);
0153 |       R1    : UInt8;
0154 |    begin
0155 |       Frame (1) := 16#40# or Cmd;
0156 |       Frame (2) := UInt8 (Shift_Right (Arg, 24));
0157 |       Frame (3) := UInt8 (Shift_Right (Arg, 16) and 16#FF#);
0158 |       Frame (4) := UInt8 (Shift_Right (Arg, 8) and 16#FF#);
0159 |       Frame (5) := UInt8 (Arg and 16#FF#);
0160 |       Frame (6) := CRC7 (Frame (1 .. 5));
0161 | 
0162 |       toolkit.spi.Select_Device(This.Chip_Select.all);
0163 |       Dummy_Clocks (1);
0164 |       for I in Frame'Range loop
0165 |          declare
0166 |             Ignored : constant UInt8 := Transfer (Frame (I));
0167 |             pragma Unreferenced (Ignored);
0168 |          begin
0169 |             null;
0170 |          end;
0171 |       end loop;
0172 | 
0173 |       for Try in 1 .. 64 loop
0174 |          R1 := Transfer (16#FF#);
0175 |          if (R1 and 16#80#) = 0 then
0176 |             return R1;
0177 |          end if;
0178 |       end loop;
0179 | 
0180 |       return 16#FF#;
0181 |    end Send_Command;
```
