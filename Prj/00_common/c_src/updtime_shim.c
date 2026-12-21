#include <stdint.h>
#include <pb_encode.h>
#include <pb_decode.h>
#include "updtime.pb.h"

#include "updtime_shim.h"

int SetUpdtime(void *buffer, int buflen,
               int32_t yy, int32_t mm, int32_t dd,
               int32_t hh, int32_t min, int32_t ss)
{
    bool status = true;
    int msglen;

    Updtime msg = Updtime_init_zero;
    pb_ostream_t stream = pb_ostream_from_buffer(buffer, buflen);
    msg.yy = yy;
    msg.mm = mm;
    msg.dd = dd;
    msg.hh = hh;
    msg.min = min;
    msg.ss = ss;
    status = pb_encode(&stream, Updtime_fields, &msg);
    if (!status)
    {
        return status;
    }

    msglen = stream.bytes_written;
    return msglen;
}

int GetUpdtime(void *buffer, int buflen,
               int32_t *yy, int32_t *mm, int32_t *dd,
               int32_t *hh, int32_t *min, int32_t *ss)
{
    bool status;

    Updtime msg = Updtime_init_zero;
    pb_istream_t stream = pb_istream_from_buffer(buffer, buflen);

    status = pb_decode(&stream, Updtime_fields, &msg);
    if (!status)
    {
        return -1;
    }
    *yy = msg.yy;
    *mm = msg.mm;
    *dd = msg.dd;
    *hh = msg.hh;
    *min = msg.min;
    *ss = msg.ss;

    return 0;
}
