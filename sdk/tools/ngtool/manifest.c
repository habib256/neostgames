#include "manifest.h"
#include "vendor/lodepng.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>

enum { LIMIT = 4096 };

static unsigned be32(const uint8_t *p)
{
    return (unsigned)p[0]<<24 | (unsigned)p[1]<<16 | (unsigned)p[2]<<8 | p[3];
}

static void identifier(const char *s, size_t max)
{
    if (!*s || strlen(s)>max || strspn(s,"ABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789")!=strlen(s)
        || (*s>='0' && *s<='9')) fail("invalid manifest identifier");
}

static char *bank_path(const char *path, const char *name)
{
    size_t dir = 0;
    for (size_t i=0; path[i]; ++i)
        if (path[i]=='/' || path[i]=='\\') dir=i+1;
    size_t len = strlen(name);
    char *p = malloc(dir+len+5);
    if (!p) fail("out of memory");
    memcpy(p,path,dir);
    memcpy(p+dir,name,len);
    memcpy(p+dir+len,".NGB",5);
    return p;
}

/* Validations indépendantes d'une animation externe. La correspondance
   des poses d'une séquence avec sa banque reste à vérifier par le lecteur. */
static unsigned word(const uint8_t *p) { return p[0]*256u+p[1]; }

static void check_table(const uint8_t *p, unsigned size)
{
    if (!memcmp(p,"NGR1",4)) {
        if (size<12 || !word(p+8) || size!=12+4*word(p+10)) fail("invalid replay header");
        for (unsigned i=12; i<size; i+=4) if (!word(p+i)) fail("invalid replay run");
        return;
    }
    int fx = !memcmp(p,"NGF1",4), seq = !memcmp(p,"NGS1",4);
    unsigned stride = fx ? 6 : seq ? 10 : 8;
    if (size<8 || !word(p+4) || word(p+6)>(unsigned)seq || size!=8+stride*word(p+4))
        fail("invalid asset table");
    for (unsigned i=8; i<size; i+=stride) {
        if (fx && (!word(p+i) || word(p+i+2)>4095 || p[i+4]>31 || p[i+5]>15))
            fail("invalid sound effect");
        if (seq && !word(p+i+2)) fail("invalid sequence duration");
    }
}

static void check_bank(BankDef *b, AssetDef *assets, int estimate)
{
    uint8_t *data = NULL;
    size_t size = 0;
    if (lodepng_load_file(&data,&size,b->path)) fail("cannot read manifest bank");
    if (size<12 || memcmp(data,"NGB1",4) || be32(data+4)!=b->count)
        fail("manifest bank signature or entry count mismatch");
    inspect_bank(data,size);
    b->size = (unsigned)size;
    if (estimate) b->packed = (unsigned)packed_size(data,size);
    b->crc = lodepng_crc32(data,size);
    for (unsigned j=0; j<b->count; ++j) {
        AssetDef *a = assets+b->first+j;
        const uint8_t *entry = data+12+24*j;
        if (memcmp(entry,a->name,16)) fail("manifest entry order or name mismatch");
        const uint8_t *p = data+be32(entry+16);
        a->size = be32(entry+20);
        a->crc = lodepng_crc32(p,a->size);
        if (!strcmp(a->type,"RAW")) continue;
        if (!strcmp(a->type,"PAL")) {
            if (a->size!=32) fail("expected a 32-byte palette");
            continue;
        }
        if (strcmp(a->type,"NGA1") && strcmp(a->type,"NGP1") && strcmp(a->type,"NGF1")
            && strcmp(a->type,"NGS1") && strcmp(a->type,"NGD1") && strcmp(a->type,"NGR1"))
            fail("unknown manifest type");
        if (a->size<4 || memcmp(p,a->type,4)) fail("asset type mismatch");
        if (!strcmp(a->type,"NGP1")) inspect_sample(p,a->size);
        else if (strcmp(a->type,"NGA1")) check_table(p,a->size);
    }
    free(data);
}

Manifest read_manifest(const char *path, int estimate)
{
    Manifest m = {0};
    m.asset = calloc(LIMIT,sizeof(*m.asset));
    m.bank = calloc(LIMIT,sizeof(*m.bank));
    if (!m.asset || !m.bank) fail("out of memory");
    uint8_t *src = NULL;
    size_t size = 0;
    if (lodepng_load_file(&src,&size,path) || !size || size>1024*1024 || memchr(src,0,size))
        fail("invalid manifest file");
    src = realloc(src,size+1);
    if (!src) fail("out of memory");
    m.tag = lodepng_crc32(src,size);
    src[size] = 0;
    BankDef *b = NULL;
    for (char *line=strtok((char *)src,"\n"); line; line=strtok(NULL,"\n")) {
        char bank[32], name[32], type[32], mask[32], extra;
        char *comment = strchr(line,'#');
        if (comment) *comment=0;
        int n = sscanf(line,"%31s %31s %31s %31s %c",bank,name,type,mask,&extra);
        if (n==EOF) continue;
        if (n!=4 || m.count>=LIMIT) fail("expected BANK NAME TYPE SCENES (4096 entries max)");
        identifier(bank,8);
        identifier(name,15);
        identifier(type,4);
        if (!b || strcmp(b->name,bank)) {
            for (unsigned i=0; i<m.banks; ++i)
                if (!strcmp(m.bank[i].name,bank)) fail("bank entries must be grouped");
            b = m.bank+m.banks++;
            strcpy(b->name,bank);
            b->path = bank_path(path,bank);
            b->first = m.count;
        }
        for (unsigned i=0; i<m.count; ++i)
            if (!strcmp(m.asset[i].name,name)) fail("duplicate manifest identifier");
        AssetDef *a = m.asset+m.count++;
        strcpy(a->name,name);
        strcpy(a->type,type);
        a->mask = number(mask,UINT32_MAX);
        if (!a->mask) fail("empty scene mask");
        b->mask |= a->mask;
        b->count++;
    }
    free(src);
    if (!m.count) fail("empty manifest");
    for (unsigned i=0; i<m.banks; ++i) check_bank(m.bank+i,m.asset,estimate);
    return m;
}

void free_manifest(Manifest *m)
{
    for (unsigned i=0; i<m->banks; ++i) free(m->bank[i].path);
    free(m->asset);
    free(m->bank);
}

static void append(Bank *out, const char *fmt, ...)
{
    char line[256];
    va_list ap;
    va_start(ap,fmt);
    int n = vsnprintf(line,sizeof(line),fmt,ap);
    va_end(ap);
    if (n<0 || (size_t)n>=sizeof(line)) fail("manifest line too long");
    /* Agrandir par pages, même pour les grands manifestes. */
    if (!out->size || (out->size-1)/4096 != (out->size+n-1)/4096) {
        out->data = realloc(out->data,((out->size+n+4095)/4096)*4096);
        if (!out->data) fail("out of memory");
    }
    memcpy(out->data+out->size,line,n);
    out->size += n;
}

static void constant(Bank *out, int c, const char *key, const char *name, unsigned value)
{
    append(out,c ? "#define NG_%s%s 0x%08Xu\n" : "NG_%s%s equ $%08X\n",key,name,value);
}

static unsigned type_code(const AssetDef *a)
{
    return be32((const uint8_t *)a->type);
}

Bank emit_manifest(const char *path, const char *output, const char *format)
{
    int c = !strcmp(format,"c");
    if (!c && strcmp(format,"asm")) fail("expected asm or c");
    if (!*output || same_file(path,output)) fail("invalid manifest output");
    Manifest m = read_manifest(path,0);
    Bank out = {0};
    if (c) append(&out,"#ifndef NG_MANIFEST_IDS_H\n#define NG_MANIFEST_IDS_H\n");
    constant(&out,c,"ASSET_TAG","",m.tag);
    constant(&out,c,"ASSET_COUNT","",m.count);
    constant(&out,c,"BANK_COUNT","",m.banks);
    for (unsigned i=0; i<m.banks; ++i) {
        BankDef *b = m.bank+i;
        if (same_file(b->path,output)) fail("output aliases a bank");
        constant(&out,c,"BANK_ID_",b->name,i);
        constant(&out,c,"BANK_SIZE_",b->name,b->size);
        constant(&out,c,"BANK_CRC_",b->name,b->crc);
        constant(&out,c,"BANK_MASK_",b->name,b->mask);
        for (unsigned j=b->first; j<b->first+b->count; ++j) {
            AssetDef *a = m.asset+j;
            constant(&out,c,"ID_",a->name,j);
            constant(&out,c,"OWNER_",a->name,i);
            constant(&out,c,"TYPE_",a->name,type_code(a));
            constant(&out,c,"SIZE_",a->name,a->size);
            constant(&out,c,"CRC_",a->name,a->crc);
            constant(&out,c,"MASK_",a->name,a->mask);
        }
    }
    if (c) append(&out,"#endif\n");
    else {
        append(&out,"NgAssetTables macro\n");
        for (unsigned i=0; i<m.banks; ++i) {
            BankDef *b = m.bank+i;
            append(&out,"NgTable_%s\n    dc.l $%08X,$%08X\n    dc.w %u,%u\n",b->name,b->size,b->crc,b->first,b->count);
            for (unsigned j=b->first; j<b->first+b->count; ++j) {
                AssetDef *a = m.asset+j;
                append(&out,"    dc.l $%08X,$%08X\n",type_code(a),a->mask);
            }
        }
        append(&out,"    endm\n");
    }
    free_manifest(&m);
    return out;
}

int audit_manifest(int argc, char **argv)
{
    if (argc<4) fail("expected at least one asset log");
    Manifest m = read_manifest(argv[2],0);
    unsigned seen[LIMIT] = {0};
    for (int i=3; i<argc; ++i) {
        uint8_t *log = NULL;
        size_t size = 0;
        if (lodepng_load_file(&log,&size,argv[i]) || size!=4+4*m.count || be32(log)!=m.tag)
            fail("wrong asset log size or manifest tag");
        for (unsigned j=0; j<m.count; ++j) seen[j] |= be32(log+4+4*j);
        free(log);
    }
    int result = 0;
    for (unsigned j=0; j<m.count; ++j) {
        AssetDef *a = m.asset+j;
        unsigned missing = seen[j]&~a->mask, unseen = a->mask&~seen[j];
        if (missing) {
            printf("undeclared %s scenes=%08X\n",a->name,missing);
            result = 2;
        }
        if (unseen) printf("unseen %s scenes=%08X\n",a->name,unseen);
    }
    free_manifest(&m);
    return result;
}
