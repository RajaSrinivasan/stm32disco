```{.ada .bg-beige #lst-patterns lst-cap="Append a row to WEATHER.CSV"}
File : sd_log.adb

0052 |    procedure Append
0053 |      (Header    : String;
0054 |       Row       : String;
0055 |       Result    : out Status;
0056 |       File_Path : String := Path)
0057 |    is
0058 |       File   : File_Descriptor;
0059 |       Code   : Status_Code;
0060 |       Amount : File_Size := 0;
0061 |    begin
0062 |       if not Is_Ready then
0063 |          Result := Not_Ready;
0064 |          return;
0065 |       end if;
0066 | 
0067 |       Code := Open (File, File_Path, Read_Write);
0068 |       if Code /= OK then
0069 |          toolkit.logs.logger.Put_Line ("Code " & Code'Image , level => toolkit.logs.INFORMATIONAL, source => "APPEND");
0070 |          Result := Write_Failed;
0071 | 
0072 |          return;
0073 |       end if;
0074 | 
0075 |       if Size (File) = 0 then
0076 |          if not Write_All (File, Header) then
0077 |             Close (File);
0078 |             Result := Write_Failed;
0079 |             return;
0080 |          end if;
0081 |       else
0082 |          Code := Seek (File, From_End, Amount);
0083 |          if Code /= OK then
0084 |             Close (File);
0085 |             Result := Write_Failed;
0086 |             return;
0087 |          end if;
0088 |       end if;
0089 | 
0090 |       if not Write_All (File, Row) then
0091 |          Close (File);
0092 |          Result := Write_Failed;
0093 |          return;
0094 |       end if;
0095 | 
0096 |       Close (File);
0097 |       Result := OK;
0098 |    end Append;
```
