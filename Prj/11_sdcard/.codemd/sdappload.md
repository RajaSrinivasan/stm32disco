```{.ada .bg-beige #lst-patterns lst-cap="Read the app name from a file"}
File : sdapp.adb

0069 |    procedure LoadAppName is
0070 |       use file_io ;
0071 |       AppNamePath : constant String := "/sd/APPNAME.TXT" ;
0072 |       AppNamePathLC : constant String := "/sd/appname.txt" ;
0073 |       AppNameLine : String(1..40) := (others => '?' ); AppNameLen : file_io.File_Size := 0 ;
0074 | 
0075 |       Code   : file_io.Status_Code;
0076 |       appnameFile : file_io.File_Descriptor ;
0077 |       appnamePtr : Integer ;
0078 |       mynamePtr : Integer := 1 ;
0079 |    begin
0080 |       Code := file_io.Open (appnameFile, AppNamePath , file_io.Read_Only);
0081 |       if Code /= file_io.OK
0082 |       then
0083 |          Log( "Unable to open AppName file");
0084 |          return ;
0085 |       end if ;
0086 |       AppNameLen := file_io.Read( appnameFile , AppNameLine(1)'Address , AppNameLine'Length );
0087 |       if AppNameLen < 1
0088 |       then
0089 |          Log( "Empty AppName");
0090 |          file_io.Close( appnameFile );
0091 |       end if ;
0092 |       Log( "AppName read as " & AppNameLine );
0093 |       if Ada.Strings.Fixed.Index( AppNameLine , "AppName: ") /= 1
0094 |       then
0095 |          Log("Missing Keyword") ;
0096 |       else
0097 |          -- Extract the Appname

...skipped...

0116 |       end if ;
0117 |       file_io.Close( appnameFile );
0118 |    end LoadAppName;
```
