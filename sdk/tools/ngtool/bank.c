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

/* Rouvrir le fichier livré. La liste source fixe les noms et leur ordre.
   Comparer par blocs, sans construire une seconde banque en mémoire. */
static int compare_entry(const uint8_t *bank, unsigned index, const char *arg)
{
    const uint8_t *entry = bank+HEADER+index*ENTRY;
    const char *name = (const char *)entry;
    const char *eq = strchr(arg,'=');
    if (!eq || !valid_name(arg,eq-arg) || !eq[1]) fail("expected NAME=path");
    if (strlen(name)!=(size_t)(eq-arg) || memcmp(name,arg,eq-arg)) {
        fprintf(stderr,"ngtool: entry %u at offset %u: expected %.*s, found %s\n",
                index,HEADER+index*ENTRY,(int)(eq-arg),arg,name);
        return 2;
    }
    unsigned offset = get(entry+16), len = get(entry+20);
    FILE *src = fopen(eq+1,"rb");
    if (!src) {
        fprintf(stderr,"ngtool: cannot open source for %s: %s\n",name,eq+1);
        return 1;
    }
    unsigned pos = 0;
    uint8_t buf[4096];
    while (pos<len) {
        size_t count = len-pos;
        if (count>sizeof(buf)) count = sizeof(buf);
        size_t got = fread(buf,1,count,src);
        size_t i = 0;
        while (i<got && buf[i]==bank[offset+pos+i]) ++i;
        pos += (unsigned)i;
        if (i<count) break;
    }
    int extra = pos==len && fgetc(src)!=EOF;
    int error = ferror(src);
    fclose(src);
    if (error) {
        fprintf(stderr,"ngtool: read failed for %s\n",name);
        return 1;
    }
    if (pos!=len || extra) {
        fprintf(stderr,"ngtool: %s mismatch at bank offset %u (source offset %u)\n",
                name,offset+pos,pos);
        return 2;
    }
    return 0;
}

int verify_bank(int argc, char **argv)
{
    if (argc<4 || argc>4099) fail("expected bank and 1 to 4096 named assets");
    uint8_t *data = NULL;
    size_t size = 0;
    unsigned err = lodepng_load_file(&data,&size,argv[2]);
    if (err) fail(lodepng_error_text(err));
    if (size<HEADER || memcmp(data,"NGB1",4)) fail("expected NGB1");
    inspect_bank(data,size);
    unsigned n = get(data+4);
    if (n!=(unsigned)(argc-3)) fail("source count differs from bank directory");
    int status = 0;
    for (unsigned i=0; i<n; ++i) {
        const uint8_t *entry = data+HEADER+i*ENTRY;
        unsigned len = get(entry+20);
        for (size_t j=strlen((const char *)entry)+1; j<16; ++j)
            if (entry[j]) fail("invalid name padding");
        for (unsigned j=0; j<i; ++j)
            if (!memcmp(entry,data+HEADER+j*ENTRY,16)) fail("duplicate asset name");
        if ((len&1) && data[get(entry+16)+len]) fail("invalid asset padding");
        status = compare_entry(data,i,argv[i+3]);
        if (status) break;
    }
    free(data);
    if (!status) printf("Verified %u assets against sources\n",n);
    return status;
}
