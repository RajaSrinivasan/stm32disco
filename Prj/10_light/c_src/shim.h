#ifndef _SHIM_H_
#define _SHIM_H_

#include <stdint.h>

int SetTimestamp(void *buffer, int buflen, 
                 int32_t _yy , int32_t _mm , int32_t _dd ,
                 int32_t _hh , int32_t _min , int32_t _ss ) ;
int GetTimestamp(void *buffer, int buflen, 
                 int32_t *_yy , int32_t *_mm , int32_t *_dd ,
                 int32_t *_hh , int32_t *_min , int32_t *_ss ) ;


int SetLight( void *buffer, int buflen,
                uint32_t ch0, uint32_t ch1, double lux, double luxir ) ;
int GetLight( void *buffer, int buflen, 
                uint32_t *ch0, uint32_t *ch1, double *lux, double *luxir ) ;

int SetLightConfig( void *buffer, int buflen,
                uint32_t gain, uint32_t integtime) ;
int GetLightConfig( void *buffer, int buflen,
                uint32_t *gain, uint32_t *integtime) ;

#endif