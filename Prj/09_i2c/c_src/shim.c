#include <stdio.h>
#include <stdint.h>
#include <pb_encode.h>
#include <pb_decode.h>
#include "temp.pb.h"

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

int SetTemperature( void *buffer, int buflen, 
                    int32_t _yy , int32_t _mm , int32_t _dd ,
                    int32_t _hh , int32_t _min , int32_t _ss ,
                    double _value) 
{
    bool status = true ;
    int msglen ;

    Temperature msg = Temperature_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.ts.yy = _yy ; msg.ts.mm = _mm ; msg.ts.dd = _dd ;
    msg.ts.hh = _hh ; msg.ts.min = _min ; msg.ts.ss = _ss ;
    msg.value = _value ;
    status = pb_encode(&stream, Temperature_fields, &msg );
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
int GetTemperature( void *buffer, int buflen, 
                int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                int32_t *_hh , int32_t *_min , int32_t *_ss ,
                double *_value ) 
{
    bool status ;

    Temperature msg = Temperature_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, Temperature_fields, &msg);
    if (!status)
    {
        return -1 ;
    }
    *_yy = msg.ts.yy ; *_mm = msg.ts.mm ; *_dd = msg.ts.dd ;
    *_hh = msg.ts.hh ; *_min = msg.ts.min ; *_ss = msg.ts.ss ; 
    *_value = msg.value ;
    return 0;
}
