```{.ada .bg-beige #lst-patterns lst-cap="Send an SD command frame in SPI mode"}
File : sd_spi.adb

0124 |    function Send_Command (Cmd : UInt8; Arg : UInt32) return UInt8 is
0125 |       Frame : UInt8_Array (1 .. 6);
0126 |       R1    : UInt8;
0127 |    begin
0128 |       Frame (1) := 16#40# or Cmd;
0129 |       Frame (2) := UInt8 (Shift_Right (Arg, 24));
0130 |       Frame (3) := UInt8 (Shift_Right (Arg, 16) and 16#FF#);
0131 |       Frame (4) := UInt8 (Shift_Right (Arg, 8) and 16#FF#);
0132 |       Frame (5) := UInt8 (Arg and 16#FF#);
0133 |       Frame (6) := CRC7 (Frame (1 .. 5));
0134 | 
0135 |       SPI_Bus.Select_SD;
0136 |       Dummy_Clocks (1);
0137 |       for I in Frame'Range loop
0138 |          declare
0139 |             Ignored : constant UInt8 := Transfer (Frame (I));
0140 |             pragma Unreferenced (Ignored);
0141 |          begin
0142 |             null;
0143 |          end;
0144 |       end loop;
0145 | 
0146 |       for Try in 1 .. 64 loop
0147 |          R1 := Transfer (16#FF#);
0148 |          if (R1 and 16#80#) = 0 then
0149 |             return R1;
0150 |          end if;
0151 |       end loop;
0152 | 
0153 |       return 16#FF#;
0154 |    end Send_Command;
```
