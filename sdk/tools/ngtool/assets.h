#ifndef NG_ASSETS_H
#define NG_ASSETS_H
#include "planar.h"

typedef struct {
    unsigned width, height, first, count, steps;
    int pivot_x, pivot_y, mirror, angle, trim;
} Animation;

void fail(const char *msg);
unsigned number(const char *s, unsigned limit);
void pair(const char *s, char delim, unsigned *a, unsigned *b);
Bank animate(const Image *source, Animation a, Format format, unsigned shifts);
int budget(int argc, char **argv);
int same_file(const char *a, const char *b);
Bank make_bank(int argc, char **argv, const char **output);
int verify_bank(int argc, char **argv);
void inspect_bank(const uint8_t *data, size_t size);
void validate_anim(const uint8_t *p, size_t size, uint8_t *bounds);
Bank visible_rects(const char *path);
void report_phases(const char *path, unsigned selected);
Bank sample(const uint8_t *src, size_t size, unsigned rate);
void inspect_sample(const uint8_t *p, size_t size);
Bank timeline(const char *path, const char *anim, int loop, int fx);
#endif
