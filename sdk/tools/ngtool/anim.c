#include "assets.h"
#include <math.h>
#include <stdlib.h>
#include <string.h>

#define BANK_LIMIT (64u*1024*1024)

static unsigned digits(const char **s, unsigned limit)
{
    unsigned v = 0;
    const char *p = *s;
    while (*p >= '0' && *p <= '9') {
        unsigned digit = *p++ - '0';
        if (v > limit/10 || v*10 + digit > limit) fail("number out of range");
        v = v*10 + digit;
    }
    if (p == *s) fail("expected a decimal number");
    *s = p;
    return v;
}

unsigned number(const char *s, unsigned limit)
{
    unsigned n = digits(&s,limit);
    if (*s) fail("unexpected character in number");
    return n;
}

void pair(const char *s, char delim, unsigned *a, unsigned *b)
{
    *a = digits(&s,4096);
    if (*s++ != delim) fail("invalid coordinate pair");
    *b = number(s,4096);
}

static void put16(uint8_t *p, unsigned n)
{
    p[0] = (uint8_t)(n >> 8);
    p[1] = (uint8_t)n;
}

/* Échantillonnage inverse au plus proche. Les coordonnées désignent les
   centres des pixels. Le cadre reste fixe même pendant la rotation. */
static void pose(const Image *src, Image *dst, Animation a, unsigned i, int left, int top)
{
    int w = a.width, h = a.height;
    unsigned frame = a.first+i/a.steps, step = i%a.steps;
    unsigned cols = src->width / w;
    const uint8_t *origin = src->pixels + (frame/cols)*h*src->width + (frame%cols)*w;
    if (!step && !a.angle && !a.mirror) {
        for (unsigned y = 0; y < dst->height; ++y)
            memcpy(dst->pixels+y*dst->width, origin+(top+y)*src->width+left, dst->width);
        return;
    }
    double angle = (a.angle + 360.0*step/a.steps)*3.141592653589793/180.0;
    double c = cos(angle), s = sin(angle);
    for (unsigned y = 0; y < dst->height; ++y) {
        for (unsigned x = 0; x < dst->width; ++x) {
            int dx = (int)x+left-a.pivot_x, dy = (int)y+top-a.pivot_y;
            int u = a.pivot_x + (int)floor(c*dx+s*dy+0.500000001);
            int v = a.pivot_y + (int)floor(c*dy-s*dx+0.500000001);
            if (a.mirror) u = w-1-u;
            dst->pixels[y*dst->width+x] = u<0 || v<0 || u>=w || v>=h ? 255 : origin[v*src->width+u];
        }
    }
}

/* Union de toutes les poses transformées et du pivot, même si la banque
   est vide d'encre. Conserver la parité de X pour les huit décalages. */
static void trim(const Image *src, Image *tile, Animation a, unsigned shifts,
                 unsigned *left, unsigned *top)
{
    unsigned x0 = a.pivot_x, y0 = a.pivot_y, x1 = x0, y1 = y0;
    for (unsigned i = 0; i < a.count*a.steps; ++i) {
        pose(src,tile,a,i,0,0);
        for (unsigned y = 0; y < a.height; ++y) {
            for (unsigned x = 0; x < a.width; ++x) {
                if (tile->pixels[y*a.width+x] == 255) continue;
                if (x < x0) x0 = x;
                if (x > x1) x1 = x;
                if (y < y0) y0 = y;
                if (y > y1) y1 = y;
            }
        }
        if (!x0 && !y0 && x1+1 == a.width && y1+1 == a.height) break;
    }
    if (shifts == 8) x0 &= ~1u;
    tile->width = (x1-x0+16) & ~15u;
    tile->height = y1-y0+1;
    *left = x0 + tile->width > a.width ? a.width-tile->width : x0;
    *top = y0;
}

Bank animate(const Image *src, Animation a, Format format, unsigned shifts)
{
    if (!a.width || !a.height || a.width%16 || a.width>320 || a.height>200 ||
        src->width%a.width || src->height%a.height)
        fail("expected a whole grid of frames up to 320x200, width divisible by 16");
    unsigned total = (src->width/a.width)*(src->height/a.height);
    if (a.first >= total) fail("first frame outside sheet");
    if (!a.count) a.count = total-a.first;
    if (a.count > total-a.first || !a.steps || a.count > 65535/a.steps)
        fail("invalid frame count");
    if (a.pivot_x < 0) { a.pivot_x = a.width/2; a.pivot_y = a.height/2; }
    if ((unsigned)a.pivot_x >= a.width || (unsigned)a.pivot_y >= a.height)
        fail("pivot outside frame");
    if (a.mirror) a.pivot_x = (int)a.width-1-a.pivot_x;
    unsigned n = a.count*a.steps;
    Bank out = {NULL,16+4*n};
    Image tile = {0};
    tile.width = a.width;
    tile.height = a.height;
    tile.pixels = malloc(a.width*a.height);
    if (!tile.pixels) fail("out of memory");
    unsigned left = 0, top = 0;
    if (a.trim) trim(src,&tile,a,shifts,&left,&top);
    size_t capacity = out.size;
    if (format == MASKED) {
        size_t bytes = (tile.width/16+1)*tile.height*shifts*10;
        if (n > (BANK_LIMIT-out.size)/bytes) fail("animation exceeds 64 MiB");
        capacity += n*bytes;
    }
    out.data = malloc(capacity);
    if (!out.data) fail("out of memory");
    memcpy(out.data,"NGA1",4);
    put16(out.data+4,n);
    put16(out.data+6,tile.width);
    put16(out.data+8,tile.height);
    put16(out.data+10,a.pivot_x-left);
    put16(out.data+12,a.pivot_y-top);
    out.data[14] = (uint8_t)shifts;
    out.data[15] = format == SPARSE;
    for (unsigned i = 0; i < n; ++i) {
        pose(src,&tile,a,i,left,top);
        Bank b = convert(&tile,format,shifts);
        if (!b.data) fail("out of memory");
        if (format == SPARSE && b.size > 65536) fail("sparse frame exceeds 64 KiB");
        if (out.size+b.size > BANK_LIMIT) fail("animation exceeds 64 MiB");
        if (capacity < out.size+b.size) {
            capacity = 2*(out.size+b.size);
            if (capacity > BANK_LIMIT) capacity = BANK_LIMIT;
            out.data = realloc(out.data,capacity);
            if (!out.data) fail("out of memory");
        }
        put16(out.data+16+4*i,(unsigned)(out.size>>16));
        put16(out.data+18+4*i,(unsigned)out.size);
        memcpy(out.data+out.size,b.data,b.size);
        out.size += b.size;
        free(b.data);
    }
    free(tile.pixels);
    return out;
}
