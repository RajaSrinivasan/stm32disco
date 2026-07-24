#include <stdio.h>
#include <stdint.h>
#include <pb_encode.h>
#include <pb_decode.h>

#include "blog.pb.h"
#include "getset.h"

int SetAnalogInput(void *buffer, int buflen, 
                        int32_t _raw , double _voltage ) 
{
    bool status = true ;
    int msglen ;

    AnalogInput msg = AnalogInput_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.Raw = _raw ;
    msg.Voltage = _voltage ;
    status = pb_encode(&stream, AnalogInput_fields, &msg );
    if (!status)
    {
        // printf("Encoding failed: %s\n", PB_GET_ERROR(&stream));
        return status ;
    }
    
    msglen = stream.bytes_written;
    return msglen;
}

int GetAnalogInput(void *buffer, int buflen, 
                        int32_t *_raw , double *_voltage ) 
{
    bool status ;

    AnalogInput msg = AnalogInput_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, AnalogInput_fields, &msg);
    if (!status)
    {
        return -1 ;
    }
    *_raw = (int32_t)msg.Raw ;
    *_voltage = msg.Voltage ;

    return 0;
}

int SetSensorsOnBoard(void *buffer, int buflen,
                      int32_t _vbat, int32_t _temp,
                      double _vbatf, double _tempf) 
{
    bool status ;
    int msglen ;
    SensorsOnBoard msg = SensorsOnBoard_init_zero ;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.Vbat = _vbat ;
    msg.Temp = _temp ;
    msg.Vbatf = _vbatf ;
    msg.Tempf = _tempf ;
    status = pb_encode(&stream, SensorsOnBoard_fields, &msg);
    if (!status)
    {
        // printf("Encoding failed: %s\n", PB_GET_ERROR(&stream));
        return -1 ;
    }
    msglen = stream.bytes_written;
    return msglen;
}

int GetSensorsOnBoard(void *buffer, int buflen,
                      int32_t *_vbat, int32_t *_temp,
                      double *_vbatf, double *_tempf) 
{
    bool status ;

    SensorsOnBoard msg = SensorsOnBoard_init_zero ;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, SensorsOnBoard_fields, &msg);
    if (!status)
    {
        return -1 ;
    }
    *_vbat  = (int32_t)msg.Vbat ;
    *_temp = (int32_t)msg.Temp ;
    *_vbatf = msg.Vbatf ;
    *_tempf = msg.Tempf ;    

    return 0;
}
