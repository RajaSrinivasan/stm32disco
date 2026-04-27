```{.ada .bg-beige #lst-patterns lst-cap="Non Blocking - transmission"}
File : serial_io-nonblocking.adb

0064 |       procedure Handle_Transmission is
0065 |       begin
0066 |          --  if Word_Lenth = 9 then
0067 |          --    -- handle the extra byte required for the 9th bit
0068 |          --  else  -- 8 data bits so no extra byte involved
0069 |          Device.Transmit(Character'Pos
0070 |                               (Outgoing_Msg.Content_At(Next_Out)));
0071 |          Next_Out := Next_Out + 1;
0072 |          --  end if;
0073 |          if Next_Out > Outgoing_Msg.Length then
0074 |             Device.Disable_Interrupts (Source => Transmission_Complete);
0075 |             Outgoing_Msg.Signal_Transmission_Complete;
0076 |             Outgoing_Msg := null;
0077 |          end if;
0078 |       end Handle_Transmission;
```
