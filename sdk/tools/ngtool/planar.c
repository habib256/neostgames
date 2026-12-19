#include "planar.h"
#include <stdlib.h>
#include <string.h>

static void word(uint8_t *out, unsigned n)
{
    out[0] = (uint8_t)(n >> 8);
    out[1] = (uint8_t)n;
}

static unsigned component(unsigned c, int ste)
{
    if (!ste) return c >> 5;
    return (c >> 5) | ((c & 16) >> 1);
}

/* Le premier pixel occupe le bit 15. Le masque conserve le fond sur un bit à 1. */
static unsigned block(const uint8_t *row, int x, int width, uint8_t *out, int mask)
{
    unsigned planes[4] = {0}, transparent = 0;
    for (int i = 0; i < 16; ++i, ++x) {
        unsigned c = x < 0 || x >= width ? 255 : row[x];
        unsigned bit = 0x8000u >> i;
        if (c == 255) transparent |= bit;
        else for (int p = 0; p < 4; ++p)
            if (c & (1u << p)) planes[p] |= bit;
    }
    if (mask) word(out, transparent);
    for (int p = 0; p < 4; ++p) word(out + 2*(mask+p), planes[p]);
    return transparent;
}

Bank convert(const Image *img, Format format, unsigned shifts)
{
    Bank bank = {0};
    if (format == PALETTE_ST || format == PALETTE_STE) {
        bank.data = calloc(32, 1);
        if (!bank.data) return bank;
        bank.size = 32;
        for (unsigned i = 0; i < img->colors; ++i) {
            unsigned rgb = 0;
            for (int p = 0; p < 3; ++p)
                rgb = rgb*16 + component(img->rgba[i][p], format == PALETTE_STE);
            word(bank.data + 2*i, rgb);
        }
        return bank;
    }

    int mask = format != IMAGE;
    int sparse = format == SPARSE;
    unsigned groups = img->width/16 + mask;
    size_t count = (size_t)groups * img->height;
    size_t flags = sparse ? 2*((count+15)/16) : 0;
    size_t stride = mask ? 10 : 8;
    bank.size = sparse ? 2*shifts : 0;
    bank.data = calloc(bank.size + shifts*(flags + count*stride), 1);
    if (!bank.data) return bank;
    for (unsigned phase = 0; phase < shifts; ++phase) {
        uint8_t *bits = bank.data + bank.size;
        if (sparse) {
            word(bank.data + 2*phase, (unsigned)bank.size);
            /* Un bloc vide de la phase précédente a pu écrire ici. */
            memset(bits, 0, flags);
        }
        bank.size += flags;
        for (size_t i = 0; i < count; ++i) {
            const uint8_t *row = img->pixels + i/groups*img->width;
            int x = (int)(i%groups)*16 - (int)(phase*16/shifts);
            unsigned m = block(row, x, img->width, bank.data + bank.size, mask);
            if (sparse && m == 0xffff) continue;
            if (sparse) bits[i/8] |= 0x80u >> (i%8);
            bank.size += stride;
        }
    }
    return bank;
}
