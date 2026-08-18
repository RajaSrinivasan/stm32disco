#ifndef BLOG_ENCODE_H
#define BLOG_ENCODE_H
#include <stdint.h>

int SetAnalogInput(void *buffer, int buflen, 
                      int32_t _raw , double _voltage ) ;
int SetSensorsOnBoard(void *buffer, int buflen,
                      int32_t _vbat, int32_t _temp,
                      double _vbatf, double _tempf); 
     
// codemd: begin  segment=cppshim caption="API to pack values into the buffer"                      
int GetAnalogInput(void *buffer, int buflen, 
                      int32_t *_raw , double *_voltage ) ;
int GetSensorsOnBoard(void *buffer, int buflen,
                      int32_t *_vbat, int32_t *_temp,
                      double *_vbatf, double *_tempf); 
// codemd: end 

#endif
