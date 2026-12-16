```{.ada .bg-beige #lst-patterns lst-cap="Read the app name from a file"}
File : sdapp.adb

0071 |    procedure LoadAppName is
0072 |       use file_io ;
0073 |       AppNamePath : constant String := "/sd/APPNAME.TXT" ;
0074 |       AppNamePathLC : constant String := "/sd/appname.txt" ;
0075 |       AppNameLine : String(1..40) := (others => '?' ); 
0076 |       AppNameLen : file_io.File_Size := 0 ;
0077 | 
0078 |       Code   : file_io.Status_Code;
0079 |       appnameFile : file_io.File_Descriptor ;
0080 |       appnamePtr : Integer ;
0081 |       mynamePtr : Integer := 1 ;
0082 |    begin
0083 |       Code := file_io.Open (appnameFile, AppNamePath , file_io.Read_Only);
0084 |       if Code /= file_io.OK
0085 |       then
0086 |          Log( "Unable to open AppName file");
0087 |          return ;
0088 |       end if ;
0089 |       AppNameLen := file_io.Read( appnameFile , 
0090 |                                   AppNameLine(1)'Address , 
0091 |                                   AppNameLine'Length );
0092 |       if AppNameLen < 1
0093 |       then
0094 |          Log( "Empty AppName");
0095 |          file_io.Close( appnameFile );
0096 |       end if ;
0097 |       Log( "AppName read as " & AppNameLine );
0098 |       if Ada.Strings.Fixed.Index( AppNameLine , "AppName: ") /= 1
0099 |       then
0100 |          Log("Missing Keyword") ;
0101 |       else
0102 |          -- Extract the Appname

...skipped...

0121 |       end if ;
0122 |       file_io.Close( appnameFile );
0123 |    end LoadAppName;
```
