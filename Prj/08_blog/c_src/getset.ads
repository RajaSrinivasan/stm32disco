with System ; use System ;
with Interfaces.C ; use Interfaces.C ;
package getset is

   function SetAnalogInput(buffer : System.Address ;
                              buflen : int ;
                              raw : int ;
                              voltage : Interfaces.C.double ) 
                           return int
   with Import => True , Convention => C , External_name => "SetAnalogInput";

   function GetAnalogInput(buffer : System.Address ;
                              buflen : int ;
                              raw : out int ; 
                              voltage : out Interfaces.C.double ) return int
   with Import => True , Convention => C , External_name => "GetAnalogInput" ;

-- codemd: begin  segment=adaapi caption="API to pack values into the buffer"
   function SetSensorsOnBoard(buffer: System.Address ; 
                              buflen : Int ; 
                              vbat : Int ;
                              temp : Int ;
                              vbatf : Interfaces.C.double ;
                              tempf : Interfaces.C.double )                              
                           return int
            with Import => True , 
                 Convention => C , 
                 External_name => "SetSensorsOnBoard";

   function GetSensorsOnBoard(buffer: System.Address ; 
                              buflen : Int ; 
                              vbat : out Int ;
                              temp : out Int ;
                              vbatf : out Interfaces.C.double ;
                              tempf : out Interfaces.C.double )                              
                           return int
            with Import => True , 
                 Convention => C , 
                 External_name => "GetSensorsOnBoard";
-- codemd: end

end getset ;
