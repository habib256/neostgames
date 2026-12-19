#include "assets.h"
#include "vendor/lodepng.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* NGB1 : en-tête de 12 octets, puis nom ASCII sur 16 et deux longs. */
enum { HEADER = 12, ENTRY = 24, MAX_BANK = 64*1024*1024 };

static unsigned get(const uint8_t *p)
{
    return (unsigned)p[0]<<24 | (unsigned)p[1]<<16 | (unsigned)p[2]<<8 | p[3];
}

static void put(uint8_t *p, unsigned x)
{
    for (int i=3; i>=0; --i) {
        p[i] = (uint8_t)x;
        x >>= 8;
    }
}

static int valid_name(const char *s, size_t n)
{
    if (!n || n>15) return 0;
    for (size_t i=0; i<n; ++i) {
        char c = s[i];
        if ((c<'A' || c>'Z') && c!='_' && (!i || c<'0' || c>'9')) return 0;
    }
    return 1;
}

Bank make_bank(int argc, char **argv, const char **output)
{
    if (argc<5 || argc>4100) fail("expected 1 to 4096 named assets and -o output");
    unsigned n = argc-4;
    Bank b = {NULL,HEADER+n*ENTRY};
    size_t cap = b.size;
    b.data = calloc(cap,1);
    if (!b.data) fail("out of memory");
    memcpy(b.data,"NGB1",4);
    put(b.data+4,n);
    unsigned index = 0;
    for (int i=2; i<argc; ++i) {
        if (!strcmp(argv[i],"-o")) {
            if (*output || ++i==argc || !*argv[i]) fail("invalid output");
            *output = argv[i];
            continue;
        }
        const char *eq = strchr(argv[i],'=');
        if (!eq || !valid_name(argv[i],eq-argv[i]) || !eq[1] || index>=n)
            fail("expected NAME=path with uppercase identifiers of 1 to 15 characters");
        uint8_t *entry = b.data+HEADER+index*ENTRY;
        memcpy(entry,argv[i],eq-argv[i]);
        for (unsigned j=0; j<index; ++j)
            if (!memcmp(entry,b.data+HEADER+j*ENTRY,16)) fail("duplicate asset name");
        uint8_t *data = NULL;
        size_t len = 0;
        unsigned err = lodepng_load_file(&data,&len,eq+1);
        if (err) fail(lodepng_error_text(err));
        if (!len || len>MAX_BANK-b.size) fail("empty asset or bank exceeds 64 MiB");
        put(entry+16,(unsigned)b.size);
        put(entry+20,(unsigned)len);
        size_t end = b.size+len+(len&1);
        if (end>cap) {
            cap = end>MAX_BANK/2 ? MAX_BANK : 2*end;
            b.data = realloc(b.data,cap);
            if (!b.data) fail("out of memory");
        }
        memcpy(b.data+b.size,data,len);
        if (len&1) b.data[end-1]=0;
        free(data);
        b.size = end;
        ++index;
    }
    if (!*output || index!=n) fail("missing -o output");
    for (int i=2; i<argc; ++i) {
        if (!strcmp(argv[i],"-o")) { ++i; continue; }
        if (same_file(*output,strchr(argv[i],'=')+1)) fail("output aliases an input");
    }
    put(b.data+8,(unsigned)b.size);
    return b;
}

void inspect_bank(const uint8_t *data, size_t size)
{
    if (size<HEADER || size>MAX_BANK || get(data+8)!=size) fail("invalid bank size");
    unsigned n = get(data+4);
    if (!n || n>4096 || HEADER+n*ENTRY>size) fail("invalid bank directory");
    size_t pos = HEADER+n*ENTRY;
    printf("NGB1: assets=%u bytes=%zu\n",n,size);
    for (unsigned i=0; i<n; ++i) {
        const uint8_t *p = data+HEADER+i*ENTRY;
        unsigned len = get(p+20);
        if (p[15] || !valid_name((const char *)p,strlen((const char *)p)) ||
            pos!=get(p+16) || !len || len>size-pos || (len&1)>size-pos-len)
            fail("invalid bank entry");
        if (len>=4 && !memcmp(data+pos,"NGA1",4)) validate_anim(data+pos,len,NULL);
        printf("%u %s offset=%zu bytes=%u\n",i,(const char *)p,pos,len);
        pos += len+(len&1);
    }
    if (pos!=size) fail("unexpected trailing data");
}
