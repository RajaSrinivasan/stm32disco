#ifndef _SHIM_H_
#define _SHIM_H_

#include <stdint.h>

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) ;
int SetTemperature( void *buffer, int buflen, 
                    int32_t _yy , int32_t _mm , int32_t _dd ,
                    int32_t _hh , int32_t _min , int32_t _ss ,
                    double _value) ;

int GetTimestamp(void *buffer, int buflen, 
                 int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                 int32_t *_hh , int32_t *_min , int32_t *_ss ) ;
int GetTemperature( void *buffer, int buflen, 
                int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                int32_t *_hh , int32_t *_min , int32_t *_ss ,
                double *_value ) ;

#endif