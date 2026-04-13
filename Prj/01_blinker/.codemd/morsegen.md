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
0151 |          -- Each symbol dot and dash are distinguished by the duration when an LED is set
0152 |          -- and after each symbol is a delay when the LED is cleared.
0153 |             when Dot =>
0154 |                Set (led) ;
0155 |                delay Span (Dot);
0156 |                Clear( led );
0157 |                delay Span (minigap);
0158 |             when Dash =>
0159 |                Set (led);
0160 |                delay Span (Dash);
0161 |                Clear(led);
0162 |                delay Span (minigap);
0163 |             when others =>
0164 |                null;
0165 |          end case;
0166 |       end loop;
0167 |       -- Once all the symbols of a letter are generated, there is an inter letter gap 
0168 |       -- before the next letter is generated.
0169 |       delay Span (gap);
0170 |    end Generate;
```
