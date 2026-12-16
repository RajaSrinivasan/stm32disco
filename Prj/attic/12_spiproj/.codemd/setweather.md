```
File : shim.c

0048 | int SetWeather( void *buffer, int buflen,
0049 |                 int32_t _yy , int32_t _mm , int32_t _dd ,
0050 |                 int32_t _hh , int32_t _min , int32_t _ss ,
0051 |                 uint32_t sample, uint32_t seconds,
0052 |                 int32_t temp_c100, uint32_t pressure_pa,
0053 |                 uint32_t humidity_p100, int32_t sd_ok )
0054 | {
0055 |     bool status = true ;
0056 | 
0057 |     Weather msg = Weather_init_zero ;
0058 |     pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
0059 |     msg.ts.yy = _yy ; msg.ts.mm = _mm ; msg.ts.dd = _dd ;
0060 |     msg.ts.hh = _hh ; msg.ts.min = _min ; msg.ts.ss = _ss ;
0061 |     msg.sample = sample ;
0062 |     msg.seconds = seconds ;
0063 |     msg.temp_c100 = temp_c100 ;
0064 |     msg.pressure_pa = pressure_pa ;
0065 |     msg.humidity_p100 = humidity_p100 ;
0066 |     msg.sd_ok = (sd_ok != 0) ;
0067 | 
0068 |     status = pb_encode(&stream, Weather_fields, &msg );
0069 |     if (!status)
0070 |     {
0071 |         return -1 ;
0072 |     }
0073 |     return stream.bytes_written;
0074 | }
```
