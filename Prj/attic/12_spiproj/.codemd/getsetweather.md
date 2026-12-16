```{.ada .bg-beige #lst-patterns lst-cap="Pack and unpack a weather sample"}
File : getset.ads

0024 |    function SetWeather
0025 |      (buffer        : System.Address;
0026 |       buflen        : int;
0027 |       yy, mm, dd    : int;
0028 |       hh, min, ss   : int;
0029 |       sample        : Unsigned_32;
0030 |       seconds       : Unsigned_32;
0031 |       temp_c100     : Integer_32;
0032 |       pressure_pa   : Unsigned_32;
0033 |       humidity_p100 : Unsigned_32;
0034 |       sd_ok         : int) return int
0035 |    with Import => True, Convention => C, External_name => "SetWeather";
0036 | 
0037 |    function GetWeather
0038 |      (buffer        : System.Address;
0039 |       buflen        : int;
0040 |       yy, mm, dd    : out int;
0041 |       hh, min, ss   : out int;
0042 |       sample        : out Unsigned_32;
0043 |       seconds       : out Unsigned_32;
0044 |       temp_c100     : out Integer_32;
0045 |       pressure_pa   : out Unsigned_32;
0046 |       humidity_p100 : out Unsigned_32;
0047 |       sd_ok         : out int) return int
0048 |    with Import => True, Convention => C, External_name => "GetWeather";
```
