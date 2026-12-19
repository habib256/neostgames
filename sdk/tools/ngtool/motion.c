#include "assets.h"
#include "vendor/lodepng.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned word(const uint8_t *p) { return p[0]*256u+p[1]; }
static unsigned offset(const uint8_t *p) { return word(p)*65536u+word(p+2); }
static void put(uint8_t *p, unsigned v) { p[0]=(uint8_t)(v>>8); p[1]=(uint8_t)v; }

/* Les bits de présence suivent les groupes sur toute la pose. On ne lit
   les masques de la phase zéro qu'après vérification de toutes les phases. */
void validate_anim(const uint8_t *p, size_t size, uint8_t *bounds)
{
    if (size<20 || size>67108864 || memcmp(p,"NGA1",4)) fail("invalid NGA1 header");
    unsigned n=word(p+4), w=word(p+6), h=word(p+8), shifts=p[14], sparse=p[15];
    if (!n || !w || w%16 || w>320 || !h || h>200 || word(p+10)>=w || word(p+12)>=h ||
        (shifts!=8 && shifts!=16) || sparse>1 || size<16+4*n || offset(p+16)!=16+4*n)
        fail("invalid animation dimensions or index");
    unsigned cols=w/16+1, groups=cols*h, map=2*((groups+15)/16);
    for (unsigned i=0; i<n; ++i) {
        size_t start=offset(p+16+4*i), end=i+1<n ? offset(p+20+4*i) : size;
        if ((start&1) || (end&1) || end<=start || end>size) fail("invalid frame offset");
        const uint8_t *frame=p+start;
        size_t length=end-start;
        if (sparse) {
            size_t pos=2*shifts;
            if (length>65536) fail("oversized sparse frame");
            for (unsigned k=0; k<shifts; ++k) {
                if (pos+map>length || word(frame+2*k)!=pos) fail("invalid phase offset");
                unsigned present=0;
                for (unsigned j=0; j<groups; ++j)
                    if (frame[pos+j/8] & (128u>>(j%8))) ++present;
                pos+=map+10*present;
            }
            if (pos!=length) fail("invalid sparse payload");
        } else if (length!=10*groups*shifts) fail("invalid masked payload");
        if (!bounds) continue;
        const uint8_t *bits=frame+2*shifts;
        const uint8_t *block=sparse ? bits+map : frame;
        unsigned left=w, top=h, right=0, bottom=0;
        for (unsigned j=0; j<groups; ++j) {
            if (sparse && !(bits[j/8] & (128u>>(j%8)))) continue;
            unsigned mask=word(block);
            block+=10;
            for (unsigned b=0; b<16; ++b) {
                unsigned x=j%cols*16+b, y=j/cols;
                if (x>=w || (mask & (32768u>>b))) continue;
                if (x<left) left=x;
                if (y<top) top=y;
                if (x>=right) right=x+1;
                if (y>=bottom) bottom=y+1;
            }
        }
        if (!right) left=top=0;
        put(bounds,left); put(bounds+2,top);
        put(bounds+4,right-left); put(bounds+6,bottom-top);
        bounds+=8;
    }
}

static uint8_t *load(const char *path, size_t *len)
{
    uint8_t *data=NULL;
    unsigned err=lodepng_load_file(&data,len,path);
    if (err) fail(lodepng_error_text(err));
    return data;
}

Bank visible_rects(const char *path)
{
    size_t size;
    uint8_t *data=load(path,&size);
    if (size<20) fail("truncated NGA1");
    Bank b={NULL,8+8*word(data+4)};
    b.data=calloc(b.size,1);
    if (!b.data) fail("out of memory");
    memcpy(b.data,"NGD1",4);
    put(b.data+4,word(data+4));
    validate_anim(data,size,b.data+8);
    free(data);
    return b;
}

/* Texte décimal strict, une entrée par ligne. Aucune conversion silencieuse. */
Bank timeline(const char *path, const char *anim, int loop, int fx)
{
    unsigned poses=0;
    if (!fx) {
        if (!anim) fail("sequence requires --anim file.nga");
        size_t len;
        uint8_t *data=load(anim,&len);
        validate_anim(data,len,NULL);
        poses=word(data+4);
        free(data);
    }
    unsigned stride=fx ? 6 : 10, count=0;
    Bank b={calloc(8+65535*stride,1),8};
    if (!b.data) fail("out of memory");
    memcpy(b.data,fx ? "NGF1" : "NGS1",4);
    put(b.data+6,loop);
    size_t len;
    uint8_t *src=load(path,&len);
    if (!len || len>4194304 || memchr(src,0,len)) fail("invalid script");
    char *text=malloc(len+1);
    if (!text) fail("out of memory");
    memcpy(text,src,len);
    text[len]=0;
    free(src);
    for (char *line=text; line<text+len;) {
        char *next=strchr(line,'\n');
        if (next) *next++=0;
        else next=text+len;
        char *comment=strchr(line,'#');
        if (comment) *comment=0;
        char *token=strtok(line," \r\t");
        line=next;
        if (!token) continue;
        if (++count>65535) fail("too many steps");
        const unsigned limits[]={fx ? 65535u : poses-1,fx ? 4095u : 65535u,
                                 fx ? 31u : 65535u,fx ? 15u : 32767u,32767u};
        unsigned v[5]={0};
        for (unsigned j=0; j<(fx ? 4u : 5u); ++j) {
            if (!token) fail("missing step field");
            int neg=!fx && j>=3 && *token=='-';
            unsigned value=number(token+neg,limits[j]+neg);
            v[j]=neg ? 0u-value : value;
            token=strtok(NULL," \r\t");
        }
        if (token || !v[fx ? 0 : 1]) fail("invalid step or zero duration");
        uint8_t *dst=b.data+b.size;
        put(dst,v[0]); put(dst+2,v[1]);
        if (fx) { dst[4]=(uint8_t)v[2]; dst[5]=(uint8_t)v[3]; }
        else { put(dst+4,v[2]); put(dst+6,v[3]); put(dst+8,v[4]); }
        b.size+=stride;
    }
    free(text);
    if (!count) fail("empty script");
    put(b.data+4,count);
    return b;
}
