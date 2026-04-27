```{.ada .bg-beige #lst-patterns lst-cap="Morse code using an LED"}
File : morsecode.adb

0143 |    procedure Generate (C : Character; led : in out STM32.Board.User_LED)
0144 |    is
0145 |       use STM32.GPIO ;
0146 |       -- The letter translates into a sequence of symbols in this code.
0147 |       code : Letter_Representation := Translate (C);
0148 |    begin
0149 |       for a in code'Range loop
0150 |          case code (a) is
0151 |          -- Each symbol dot and dash are distinguished by the duration 
0152 |          --  when an LED is set and after each symbol is a delay 
0153 |          --  when the LED is cleared.
0154 |             when Dot =>
0155 |                Set (led) ;
0156 |                delay Span (Dot);
0157 |                Clear( led );
0158 |                delay Span (minigap);
0159 |             when Dash =>
0160 |                Set (led);
0161 |                delay Span (Dash);
0162 |                Clear(led);
0163 |                delay Span (minigap);
0164 |             when others =>
0165 |                null;
0166 |          end case;
0167 |       end loop;
0168 |       -- Once all the symbols of a letter are generated, 
0169 |       --  there is an inter letter gap before the next letter is generated.
0170 |       delay Span (gap);
0171 |    end Generate;
```
