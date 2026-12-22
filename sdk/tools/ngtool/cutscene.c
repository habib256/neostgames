#include "manifest.h"
#include "vendor/lodepng.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* NGC1 : en-tête de 16 octets, puis cinq mots par instruction.
   Les identifiants croissants rendent impossibles les attentes en avant. */
static void word(uint8_t *p, unsigned value)
{
    p[0] = (uint8_t)(value>>8);
    p[1] = (uint8_t)value;
}

static unsigned coord(const char *text)
{
    if (*text=='-') return 0u-number(text+1,32768);
    return number(text,32767);
}

static unsigned lookup(const Manifest *m, const char *name, unsigned scene, unsigned op)
{
    for (unsigned i=0; i<m->count; ++i) {
        const AssetDef *a = m->asset+i;
        if (strcmp(a->name,name)) continue;
        if (!(a->mask&scene)) fail("asset unavailable in this scene");
        int raw = !strcmp(a->type,"RAW");
        if (op==3) {
            if (strcmp(a->type,"NGA1") && strcmp(a->type,"NGS1")) fail("expected animation or sequence");
        } else if (op==5) {
            if (strcmp(a->type,"NGP1") && strcmp(a->type,"NGF1")) fail("expected sample or YM effect");
        } else if (op!=4 && !raw) fail("expected RAW scene asset");
        return i;
    }
    fail("unknown scene asset");
    return 0;
}

Bank compile_scene(const char *path, const char *list, unsigned scene, const char *dst)
{
    if (!scene || (scene&(scene-1))) fail("expected one scene bit");
    if (!*dst || same_file(path,dst) || same_file(list,dst)) fail("invalid scene output");
    Manifest m = read_manifest(list,0);
    for (unsigned i=0; i<m.banks; ++i)
        if (same_file(m.bank[i].path,dst)) fail("output aliases a bank");
    uint8_t *src = NULL;
    size_t size = 0;
    if (lodepng_load_file(&src,&size,path) || !size || size>1048576 || memchr(src,0,size))
        fail("invalid scene script");
    src = realloc(src,size+1);
    if (!src) fail("out of memory");
    src[size] = 0;
    Bank b = {calloc(16+4096*10,1),16};
    if (!b.data) fail("out of memory");
    memcpy(b.data,"NGC1",4);
    word(b.data+4,m.tag>>16);
    word(b.data+6,m.tag);
    word(b.data+8,scene>>16);
    word(b.data+10,scene);
    unsigned ids = 0, count = 0;
    const char *commands[] = {"backdrop","dialogue","animate","move","sound","fade","wipe"};
    for (char *line=(char *)src; line<(char *)src+size;) {
        char *next = strchr(line,'\n');
        if (next) *next++ = 0;
        else next = (char *)src+size;
        char *comment = strchr(line,'#');
        if (comment) *comment = 0;
        char *args[5];
        unsigned n = 0;
        for (char *t=strtok(line," \r\t"); t; t=strtok(NULL," \r\t")) {
            if (n==5) fail("too many command arguments");
            args[n++] = t;
        }
        line = next;
        if (!n) continue;
        if (++count>4096) fail("scene exceeds 4096 records");
        uint8_t *p = b.data+b.size;
        b.size += 10;
        if (!strcmp(args[0],"wait") || !strcmp(args[0],"delay")) {
            if (n!=2) fail("expected wait ID or delay TICKS");
            int wait = !strcmp(args[0],"wait");
            unsigned value = number(args[1],wait ? ids : 65535);
            if (!value) fail("zero wait or delay");
            word(p,wait ? 8 : 9);
            word(p+2,value);
        } else {
            unsigned op = 1;
            while (op<=7 && strcmp(args[0],commands[op-1])) ++op;
            if (op>7 || n!=(op==4 ? 5u : 3u)) fail("invalid scene command");
            if (++ids>256 || number(args[1],256)!=ids) fail("expected consecutive operation IDs starting at 1");
            word(p,op);
            word(p+2,ids);
            word(p+4,lookup(&m,args[2],scene,op));
            if (op==4) {
                word(p+6,coord(args[3]));
                word(p+8,coord(args[4]));
            }
        }
    }
    if (!ids) fail("empty scene");
    word(b.data+12,count);
    word(b.data+14,ids);
    free(src);
    free_manifest(&m);
    return b;
}
