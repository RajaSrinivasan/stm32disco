with System ; use System ;
with Interfaces.C ; use Interfaces.C ;
package getset is

   function SetTimestamp(buffer : System.Address ;
                              buflen : int ;
                              yy,mm,dd : int ;
                              hh,min,ss : int ) 
                           return int
   with Import => True , Convention => C , External_name => "SetTimestamp";

   function GetTimestamp(buffer : System.Address ;
                              buflen : int ;
                              yy,mm,dd : out int ;
                              hh,min,ss : out int ) return int
   with Import => True , Convention => C , External_name => "GetTimestamp" ;

   function SetTemperature(buffer : System.Address ;
                              buflen : int ;
                              yy,mm,dd : int ;
                              hh,min,ss : int ;
                              value : Interfaces.C.double ) 
                           return int
   with Import => True , Convention => C , External_name => "SetTemperature";

   function GetTemperature(buffer : System.Address ;
                              buflen : int ;
                              yy,mm,dd : out int ;
                              hh,min,ss : out int ;
                              value : out Interfaces.C.double ) return int
   with Import => True , Convention => C , External_name => "GetTemperature" ;

end getset ;
