```{.ada .bg-beige #lst-patterns lst-cap="Append a row to WEATHER.CSV"}
File : sd_log.adb

0045 |    procedure Append (Header : String; Row : String; Result : out Status) is
0046 |       File   : File_Descriptor;
0047 |       Code   : Status_Code;
0048 |       Amount : File_Size := 0;
0049 |    begin
0050 |       if not Is_Ready then
0051 |          Result := Not_Ready;
0052 |          return;
0053 |       end if;
0054 | 
0055 |       Code := Open (File, Path, Read_Write);
0056 |       if Code /= OK then
0057 |          Result := Write_Failed;
0058 |          return;
0059 |       end if;
0060 | 
0061 |       if Size (File) = 0 then
0062 |          if not Write_All (File, Header) then
0063 |             Close (File);
0064 |             Result := Write_Failed;
0065 |             return;
0066 |          end if;
0067 |       else
0068 |          Code := Seek (File, From_End, Amount);
0069 |          if Code /= OK then
0070 |             Close (File);
0071 |             Result := Write_Failed;
0072 |             return;
0073 |          end if;
0074 |       end if;
0075 | 
0076 |       if not Write_All (File, Row) then
0077 |          Close (File);
0078 |          Result := Write_Failed;
0079 |          return;
0080 |       end if;
0081 | 
0082 |       Close (File);
0083 |       Result := OK;
0084 |    end Append;
```
