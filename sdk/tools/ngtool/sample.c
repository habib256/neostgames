#include "assets.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const unsigned rates[] = {6258,12517,25033,50066};

static unsigned le16(const uint8_t *p)
{
    return p[0] | (unsigned)p[1]<<8;
}

static uint32_t le32(const uint8_t *p)
{
    return le16(p) | (uint32_t)le16(p+2)<<16;
}

static int channel(const uint8_t *p, unsigned bytes)
{
    if (bytes==1) return ((int)*p-128)*256;
    int n = (int)le16(p);
    return n>=32768 ? n-65536 : n;
}

static int mono(const uint8_t *p, unsigned bytes, unsigned channels)
{
    int a = channel(p,bytes);
    return channels==1 ? a : (a+channel(p+bytes,bytes))/2;
}

Bank sample(const uint8_t *src, size_t size, unsigned rate)
{
    unsigned mode = 0;
    while (mode<4 && rates[mode]!=rate) ++mode;
    if (mode==4) fail("expected --rate 6258, 12517, 25033 or 50066");
    if (size<12 || memcmp(src,"RIFF",4) || memcmp(src+8,"WAVE",4) || le32(src+4)!=size-8)
        fail("expected a RIFF WAV file");
    const uint8_t *fmt = NULL, *pcm = NULL;
    unsigned length = 0;
    for (size_t pos=12; pos<size;) {
        if (size-pos<8) fail("truncated WAV chunk");
        const uint8_t *id = src+pos;
        unsigned n = le32(id+4);
        pos += 8;
        if ((uint64_t)n+(n&1)>size-pos) fail("truncated WAV data");
        if (!memcmp(id,"fmt ",4)) {
            if (fmt || n<16) fail("invalid WAV format");
            fmt = src+pos;
        } else if (!memcmp(id,"data",4)) {
            if (pcm) fail("duplicate WAV data");
            pcm = src+pos;
            length = n;
        }
        pos += (size_t)n+(n&1);
    }
    if (!fmt || !length || le16(fmt)!=1) fail("expected nonempty PCM WAV");
    unsigned channels = le16(fmt+2), hz = le32(fmt+4), bits = le16(fmt+14);
    unsigned bytes = bits/8, stride = bytes*channels;
    if ((channels!=1 && channels!=2) || (bits!=8 && bits!=16) || !hz ||
        le16(fmt+12)!=stride || le32(fmt+8)!=(uint64_t)hz*stride || length%stride)
        fail("invalid mono or stereo PCM 8/16");
    unsigned frames = length/stride;
    uint64_t count = ((uint64_t)frames*rate+hz-1)/hz;
    if (count>524288) fail("sample exceeds 512 KiB");
    unsigned len = ((unsigned)count+1)&~1u;
    Bank b = {calloc(12+len,1),12+len};
    if (!b.data) fail("out of memory");
    memcpy(b.data,"NGP1",4);
    b.data[4] = 1;
    b.data[5] = mode;
    b.data[6] = rate>>8;
    b.data[7] = rate;
    for (unsigned i=0; i<4; ++i) b.data[11-i] = len>>(8*i);
    /* Interpolation linéaire en phase absolue, sans dérive cumulée. */
    for (unsigned i=0; i<count; ++i) {
        uint64_t phase = (uint64_t)i*hz;
        unsigned j = phase/rate, frac = phase%rate;
        const uint8_t *p = pcm+(size_t)j*stride;
        int a = mono(p,bytes,channels);
        int next = j+1<frames ? mono(p+stride,bytes,channels) : a;
        int v = a+(int)((int64_t)(next-a)*frac/rate);
        b.data[12+i] = (v+32768)/256-128;
    }
    return b;
}

void inspect_sample(const uint8_t *p, size_t size)
{
    if (size<14 || size>524300 || (size&1) || p[4]!=1 || p[5]>3 ||
        (p[6]*256u+p[7])!=rates[p[5]] ||
        ((uint32_t)p[8]<<24 | p[9]<<16 | p[10]<<8 | p[11])!=size-12)
        fail("invalid NGP1 sample");
    printf("NGP1: mono s8 rate=%u samples=%zu\n",rates[p[5]],size-12);
}
