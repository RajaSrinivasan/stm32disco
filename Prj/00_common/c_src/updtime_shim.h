#ifndef UPDTIME_SHIM_H_
#define UPDTIME_SHIM_H_

#include <stdint.h>

/* Pack / unpack Updtime. Names stay distinct from project SetTimestamp shims. */
int SetUpdtime(void *buffer, int buflen,
               int32_t yy, int32_t mm, int32_t dd,
               int32_t hh, int32_t min, int32_t ss);
int GetUpdtime(void *buffer, int buflen,
               int32_t *yy, int32_t *mm, int32_t *dd,
               int32_t *hh, int32_t *min, int32_t *ss);

#endif
