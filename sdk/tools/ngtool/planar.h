#ifndef NG_PLANAR_H
#define NG_PLANAR_H
#include <stdint.h>
#include <stddef.h>

typedef struct {
    unsigned width, height, colors;
    uint8_t rgba[16][4];
    uint8_t *pixels; /* Indices de 0 à 15, 255 pour un pixel transparent. */
} Image;

typedef enum { IMAGE, MASKED, SPARSE, PALETTE_ST, PALETTE_STE } Format;

typedef struct {
    uint8_t *data;
    size_t size;
} Bank;

Bank convert(const Image *img, Format format, unsigned shifts);
#endif
