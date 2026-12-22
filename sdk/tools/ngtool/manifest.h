#ifndef NG_MANIFEST_H
#define NG_MANIFEST_H
#include "assets.h"

typedef struct {
    char name[16], type[5];
    unsigned mask, size, crc;
} AssetDef;

typedef struct {
    char name[9];
    char *path;
    unsigned first, count, mask, size, crc, packed;
} BankDef;

typedef struct {
    unsigned banks, count, tag;
    BankDef *bank;
    AssetDef *asset;
} Manifest;

size_t packed_size(const uint8_t *data, size_t size);
Manifest read_manifest(const char *path, int estimate);
void free_manifest(Manifest *m);
Bank emit_manifest(const char *path, const char *output, const char *format);
Bank compile_scene(const char *path, const char *list, unsigned scene, const char *dst);
int audit_manifest(int argc, char **argv);
#endif
