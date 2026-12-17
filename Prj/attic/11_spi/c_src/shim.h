#ifndef _SHIM_H_
#define _SHIM_H_

#include <stdint.h>

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) ;
int GetTimestamp(void *buffer, int buflen, 
                 int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                 int32_t *_hh , int32_t *_min , int32_t *_ss ) ;

int GetWeather(void *buffer, int buflen, 
                uint32_t *_sample , uint32_t *_seconds ,
                int32_t *_temp_c100 , uint32_t *_pressure_pa , uint32_t *_humidity_p100 );

int SetWeather(void *buffer, int buflen, 
               uint32_t _sample , uint32_t _seconds ,
               int32_t _temp_c100 , uint32_t _pressure_pa , uint32_t _humidity_p100 );

#endif