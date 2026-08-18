```{.ada .bg-beige #lst-patterns lst-cap="Message Buffer Definition"}
File : toolkit-messages.ads

0121 |    type Buffer is tagged limited 
0122 |    record
0123 |       Status : Status_Type := Buffer_Empty ;
0124 |       Storage : Storage_Array( 1..MAX_SIZE );
0125 |       Stored : Storage_Count := 0 ;
0126 |       Next_Out : Storage_Offset := 0 ;
0127 |       Next_In : Storage_Offset := 0 ;
0128 |       Reception_Complete    : Suspension_Object;
0129 |       Transmission_Complete : Suspension_Object;
0130 |       Error_Status          : Error_Conditions := No_Error_Detected;     
0131 |    end record ;
0132 |    function CalcChecksum( This : in out Buffer ) return Storage_Element ;
0133 |    procedure CalcChecksum( This : in out Buffer );                     
0134 |    function VerifyChecksum( This : in out Buffer ) return Boolean ;    
0135 |                                                                        
```
