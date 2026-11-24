#ifndef _SHIM_H_
#define _SHIM_H_

#include <stdint.h>

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) ;
int GetTimestamp(void *buffer, int buflen, 
                 int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                 int32_t *_hh , int32_t *_min , int32_t *_ss ) ;

int SetWeather( void *buffer, int buflen,
                int32_t _yy , int32_t _mm , int32_t _dd ,
                int32_t _hh , int32_t _min , int32_t _ss ,
                uint32_t sample, uint32_t seconds,
                int32_t temp_c100, uint32_t pressure_pa,
                uint32_t humidity_p100, int32_t sd_ok ) ;
int GetWeather( void *buffer, int buflen,
                int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                int32_t *_hh , int32_t *_min , int32_t *_ss ,
                uint32_t *sample, uint32_t *seconds,
                int32_t *temp_c100, uint32_t *pressure_pa,
                uint32_t *humidity_p100, int32_t *sd_ok ) ;

#endif
