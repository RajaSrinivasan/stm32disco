```{.ada .bg-beige #lst-patterns lst-cap="Logging interface"}
File : toolkit-logs.ads

0016 |    procedure Put_Line (This : String) ;
0017 | 
0018 |    protected Logger 
0019 | 
0020 |       with Priority => System.Priority'Last is
0021 | 
0022 |       entry Put_Line( this : String ;
0023 |          level : message_level_type := INFORMATIONAL ;
0024 |          source : Source_Name_Type := Default_Source_Name ) ;
0025 | 
0026 |       entry Get( msg : in out Message_Buffers.Message ; 
0027 |          level : out message_level_type ; 
0028 |          source : out Source_Name_Type ) ;
0029 | 
0030 |    private
0031 |       initialized : Boolean := False ;
```
