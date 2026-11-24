#include <stdio.h>
#include <stdint.h>
#include <pb_encode.h>
#include <pb_decode.h>
#include "weather.pb.h"

#include "shim.h"

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) 
{
    bool status = true ;

    Timestamp msg = Timestamp_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.yy = _yy ; msg.mm = _mm ; msg.dd = _dd ;
    msg.hh = _hh ; msg.min = _min ; msg.ss = _ss ;
    status = pb_encode(&stream, Timestamp_fields, &msg );
    if (!status)
    {
        return -1 ;
    }
    return stream.bytes_written;
}

int GetTimestamp(void *buffer, int buflen, 
                 int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                 int32_t *_hh , int32_t *_min , int32_t *_ss ) 
{
    bool status ;

    Timestamp msg = Timestamp_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, Timestamp_fields, &msg);
    if (!status)
    {
        return -1 ;
    }
    *_yy = msg.yy ; *_mm = msg.mm ; *_dd = msg.dd ;
    *_hh = msg.hh ; *_min = msg.min ; *_ss = msg.ss ; 

    return 0;
}

// codemd: begin segment=setweather caption="Pack a weather sample with nanopb"
int SetWeather( void *buffer, int buflen,
                int32_t _yy , int32_t _mm , int32_t _dd ,
                int32_t _hh , int32_t _min , int32_t _ss ,
                uint32_t sample, uint32_t seconds,
                int32_t temp_c100, uint32_t pressure_pa,
                uint32_t humidity_p100, int32_t sd_ok )
{
    bool status = true ;

    Weather msg = Weather_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.ts.yy = _yy ; msg.ts.mm = _mm ; msg.ts.dd = _dd ;
    msg.ts.hh = _hh ; msg.ts.min = _min ; msg.ts.ss = _ss ;
    msg.sample = sample ;
    msg.seconds = seconds ;
    msg.temp_c100 = temp_c100 ;
    msg.pressure_pa = pressure_pa ;
    msg.humidity_p100 = humidity_p100 ;
    msg.sd_ok = (sd_ok != 0) ;

    status = pb_encode(&stream, Weather_fields, &msg );
    if (!status)
    {
        return -1 ;
    }
    return stream.bytes_written;
}
// codemd: end

int GetWeather( void *buffer, int buflen,
                int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                int32_t *_hh , int32_t *_min , int32_t *_ss ,
                uint32_t *sample, uint32_t *seconds,
                int32_t *temp_c100, uint32_t *pressure_pa,
                uint32_t *humidity_p100, int32_t *sd_ok )
{
    bool status ;

    Weather msg = Weather_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, Weather_fields, &msg);
    if (!status)
    {
        return -1 ;
    }
    *_yy = msg.ts.yy ; *_mm = msg.ts.mm ; *_dd = msg.ts.dd ;
    *_hh = msg.ts.hh ; *_min = msg.ts.min ; *_ss = msg.ts.ss ;
    *sample = msg.sample ;
    *seconds = msg.seconds ;
    *temp_c100 = msg.temp_c100 ;
    *pressure_pa = msg.pressure_pa ;
    *humidity_p100 = msg.humidity_p100 ;
    *sd_ok = msg.sd_ok ? 1 : 0 ;

    return 0;
}
