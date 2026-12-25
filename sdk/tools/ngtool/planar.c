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

/* Convertir une seule fois les seize indices. Le cinquième mot indique
   les pixels opaques, ce qui donne deux groupes de garde entièrement nuls. */
static void block(const uint8_t *row, uint16_t *planes)
{
    unsigned a = 0, b = 0, c = 0, d = 0, opaque = 0;
    for (unsigned i = 0; i < 16; ++i) {
        unsigned v = row[i];
        if (v == 255) continue;
        unsigned bit = 0x8000u >> i;
        opaque |= bit;
        if (v & 1) a |= bit;
        if (v & 2) b |= bit;
        if (v & 4) c |= bit;
        if (v & 8) d |= bit;
    }
    planes[0] = a;
    planes[1] = b;
    planes[2] = c;
    planes[3] = d;
    planes[4] = opaque;
}

static uint16_t shifted(uint16_t left, uint16_t right, unsigned shift)
{
    return (uint16_t)((((uint32_t)left << 16) | right) >> shift);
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

    if (!img->width || img->width%16 || !img->height) return bank;
    if (format == IMAGE) {
        bank.size = (size_t)img->width * img->height / 2;
        bank.data = malloc(bank.size);
        if (!bank.data) return bank;
        for (size_t i = 0; i < bank.size; i += 8) {
            uint16_t planes[5];
            block(img->pixels + i*2, planes);
            for (unsigned p = 0; p < 4; ++p) word(bank.data+i+2*p, planes[p]);
        }
        return bank;
    }

    /* Les sprites sont limités à 320 pixels. Garder une seule ligne
       en mémoire et avancer indépendamment dans chaque phase. */
    if (img->width > 320 || (shifts != 8 && shifts != 16)) return bank;
    int sparse = format == SPARSE;
    unsigned groups = img->width/16 + 1;
    size_t count = (size_t)groups * img->height;
    size_t flags = sparse ? 2*((count+15)/16) : 0;
    size_t stride = flags + count*10;
    size_t index = sparse ? 2*shifts : 0;
    bank.data = calloc(index + shifts*stride, 1);
    if (!bank.data) return bank;
    uint16_t line[22][5] = {{0}};
    uint8_t *cursor[16];
    for (unsigned k = 0; k < shifts; ++k)
        cursor[k] = bank.data + index + k*stride + flags;
    for (unsigned y = 0; y < img->height; ++y) {
        const uint8_t *row = img->pixels + y*img->width;
        for (unsigned j = 1; j < groups; ++j) block(row+16*(j-1), line[j]);
        for (unsigned k = 0; k < shifts; ++k) {
            unsigned shift = k*(16/shifts);
            uint8_t *bits = bank.data + index + k*stride;
            uint8_t *out = cursor[k];
            for (unsigned j = 0; j < groups; ++j) {
                unsigned opaque = shifted(line[j][4],line[j+1][4],shift);
                if (sparse) {
                    if (!opaque) continue;
                    unsigned i = y*groups + j;
                    bits[i/8] |= 0x80u >> (i%8);
                }
                word(out, ~opaque);
                for (unsigned p = 0; p < 4; ++p)
                    word(out+2+2*p, shifted(line[j][p],line[j+1][p],shift));
                out += 10;
            }
            cursor[k] = out;
        }
    }
    bank.size = index + shifts*stride;
    if (sparse) {
        /* Rapprocher les phases sans deuxième banque ni carte temporaire. */
        bank.size = index;
        for (unsigned k = 0; k < shifts; ++k) {
            uint8_t *start = bank.data + index + k*stride;
            size_t bytes = (size_t)(cursor[k] - start);
            word(bank.data+2*k, (unsigned)bank.size);
            memmove(bank.data+bank.size, start, bytes);
            bank.size += bytes;
        }
    }
    return bank;
}
