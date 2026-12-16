```{.ada .bg-beige #lst-patterns lst-cap="Append a row to WEATHER.CSV"}
File : sd_log.adb

0057 |    procedure Append
0058 |      (Header    : String;
0059 |       Row       : String;
0060 |       Result    : out Status;
0061 |       File_Path : String := Path)
0062 |    is
0063 |       File   : File_Descriptor;
0064 |       Code   : Status_Code;
0065 |       Amount : File_Size := 0;
0066 |    begin
0067 |       if not Is_Ready then
0068 |          Result := Not_Ready;
0069 |          return;
0070 |       end if;
0071 | 
0072 |       Code := Open (File, File_Path, Read_Write);
0073 |       if Code /= OK then
0074 |          toolkit.logs.logger.Put_Line ("Code " & Code'Image , level => toolkit.logs.INFORMATIONAL, source => "APPEND");
0075 |          Result := Write_Failed;
0076 | 
0077 |          return;
0078 |       end if;
0079 | 
0080 |       if Size (File) = 0 then
0081 |          if not Write_All (File, Header) then
0082 |             Close (File);
0083 |             Result := Write_Failed;
0084 |             return;
0085 |          end if;
0086 |       else
0087 |          Code := Seek (File, From_End, Amount);
0088 |          if Code /= OK then
0089 |             Close (File);
0090 |             Result := Write_Failed;
0091 |             return;
0092 |          end if;
0093 |       end if;
0094 | 
0095 |       if not Write_All (File, Row) then
0096 |          Close (File);
0097 |          Result := Write_Failed;
0098 |          return;
0099 |       end if;
0100 | 
0101 |       Close (File);
0102 |       Result := OK;
0103 |    end Append;
```
