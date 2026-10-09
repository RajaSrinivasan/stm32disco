#include <stdio.h>
#include <stdint.h>
#include <pb_encode.h>
#include <pb_decode.h>
#include "lightsensor.pb.h"

#include "shim.h"

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) 
{
    bool status = true ;
    int msglen ;

    Timestamp msg = Timestamp_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.yy = _yy ; msg.mm = _mm ; msg.dd = _dd ;
    msg.hh = _hh ; msg.min = _min ; msg.ss = _ss ;
    status = pb_encode(&stream, Timestamp_fields, &msg );
    if (!status)
    {
        // printf("Encoding failed: %s\n", PB_GET_ERROR(&stream));
        return status ;
    }
    
    msglen = stream.bytes_written;
    return msglen;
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

int SetLight( void *buffer, int buflen,
                uint32_t ch0, uint32_t ch1, double lux, double luxir ) 
{
    bool status = true ;
    int msglen ;

    Light msg = Light_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.ch0 = ch0 ;
    msg.ch1 = ch1 ;
    msg.lux = lux ;
    msg.luxir = luxir ;

    status = pb_encode(&stream, Light_fields, &msg );
    if (!status)
    {
        // printf("Encoding failed: %s\n", PB_GET_ERROR(&stream));
        return status ;
    }
    
    msglen = stream.bytes_written;
    return msglen;

}

int GetLight( void *buffer, int buflen, 
                uint32_t *ch0, uint32_t *ch1, double *lux, double *luxir ) 
{
    bool status ;

    Light msg = Light_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, Light_fields, &msg);
    if (!status)
    {
        return -1 ;
    }

    *ch0 = msg.ch0 ;
    *ch1 = msg.ch1 ;
    *lux = msg.lux ;
    *luxir = msg.luxir ;

    return 0;
}

int SetLightConfig( void *buffer, int buflen,
                uint32_t gain, uint32_t integtime) 
{
    return 0 ;
}

int GetLightConfig( void *buffer, int buflen,
                uint32_t *gain, uint32_t *integtime) 
{
    return 0 ;
}