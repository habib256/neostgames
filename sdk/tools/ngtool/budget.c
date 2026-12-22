#include "manifest.h"
#include "vendor/lodepng.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static uint32_t read32(const uint8_t *p)
{
    return (uint32_t)p[0]<<24 | (uint32_t)p[1]<<16 | (unsigned)p[2]<<8 | p[3];
}

static size_t extra(size_t n, unsigned threshold)
{
    return n < threshold ? 0 : 1+(n-threshold)/255;
}

/* Même recherche gloutonne que RaidPack.compresse(lazy: false).
   Chaque chaîne relie les mots de même empreinte. Seules les occurrences
   du mot exact comptent parmi les 32 essais. Aucun flux temporaire. */
size_t packed_size(const uint8_t *data, size_t size)
{
    uint32_t *head = calloc(65536,sizeof(*head));
    uint32_t *prev = malloc(65536*sizeof(*prev));
    if (!head || !prev) fail("out of memory");
    size_t next = 0, start = 0, result = 0;
    for (size_t i = 0; i+4 <= size; ++i) {
        uint32_t key = read32(data+i);
        unsigned hash = (key*2654435761u)>>16;
        uint32_t link = head[hash];
        prev[i&65535] = link;
        head[hash] = (uint32_t)i+1;
        if (i < next) continue;
        size_t best = 3, limit = size-i > 65535 ? 65535 : size-i;
        unsigned tries = 0;
        while (link && i-(link-1) <= 65535 && tries<32) {
            size_t j = link-1;
            link = prev[j&65535];
            if (read32(data+j) != key) continue;
            ++tries;
            if (data[j+best] != data[i+best]) continue;
            size_t len = 4;
            while (len < limit && data[i+len] == data[j+len]) ++len;
            if (len > best) best = len;
            if (best == limit) break;
        }
        if (best < 4) continue;
        size_t literals = i-start;
        result += 3+literals+extra(literals,15)+extra(best,19);
        start = next = i+best;
    }
    free(prev);
    free(head);
    return result+1+(size-start)+extra(size-start,15);
}

static unsigned byte_count(const char *arg)
{
    size_t n = strlen(arg);
    if (!n || n>11) fail("invalid byte count");
    char buf[12];
    memcpy(buf,arg,n+1);
    char suffix = buf[n-1];
    unsigned scale = 1;
    if (suffix=='k' || suffix=='K') scale = 1024;
    if (suffix=='m' || suffix=='M') scale = 1024*1024;
    if (scale>1) buf[n-1] = 0;
    return number(buf,UINT32_MAX/scale)*scale;
}

int budget(int argc, char **argv)
{
    unsigned long long ram = 0, disk = 0, packed = 0;
    unsigned limit = 0, reserve = 0, files = 0;
    int prg = 0, transition = 0;
    const char *areas[] = {"--screens","--audio","--stack","--scratch"};
    unsigned specified = 0;
    for (int i = 2; i < argc; ++i) {
        if (!strcmp(argv[i],"--transition")) {
            if (transition || i+3>=argc) fail("expected --transition manifest FROM TO");
            transition = 1;
            Manifest m = read_manifest(argv[++i],1);
            unsigned from = number(argv[++i],UINT32_MAX);
            unsigned to = number(argv[++i],UINT32_MAX);
            if (!from || !to || (from&(from-1)) || (to&(to-1))) fail("expected two single scene bits");
            unsigned seen = 0;
            uint64_t shared = 0, outgoing = 0, incoming = 0;
            for (unsigned j=0; j<m.banks; ++j) {
                BankDef *b = m.bank+j;
                seen |= b->mask;
                if (!(b->mask&(from|to))) continue;
                if (!(b->mask&from)) incoming += b->size;
                else if (!(b->mask&to)) outgoing += b->size;
                else shared += b->size;
                printf("%s disk=%u unpacked=%u scratch=0\n",b->path,b->size,b->size);
                ram += b->size;
                disk += b->size;
                packed += b->packed;
                ++files;
            }
            if (!(seen&from) || !(seen&to)) fail("unknown scene bit");
            printf("Transition shared=%llu outgoing=%llu incoming=%llu\n",
                   (unsigned long long)shared,(unsigned long long)outgoing,(unsigned long long)incoming);
            free_manifest(&m);
            continue;
        }
        unsigned area = 0;
        while (area<4 && strcmp(argv[i],areas[area])) ++area;
        if (area<4) {
            if (++i>=argc || (specified&(1u<<area))) fail("missing or duplicate RAM area");
            specified |= 1u<<area;
            unsigned bytes = byte_count(argv[i]);
            ram += bytes;
            printf("%s ram=%u\n",areas[area]+2,bytes);
            continue;
        }
        if (!strcmp(argv[i],"--ram") || !strcmp(argv[i],"--reserve")) {
            int is_ram = !strcmp(argv[i],"--ram");
            if (++i >= argc) fail("missing byte count");
            unsigned n = byte_count(argv[i]);
            if (is_ram) {
                if (!n) fail("invalid RAM limit");
                limit = n;
            } else reserve = n;
            continue;
        }
        int program = !strcmp(argv[i],"--prg");
        if (program) {
            if (++i >= argc || prg) fail("expected one TOS program");
            prg = 1;
        } else if (argv[i][0]=='-') fail("unknown budget option");
        uint8_t *data = NULL;
        size_t size = 0;
        unsigned err = lodepng_load_file(&data,&size,argv[i]);
        if (err) fail(lodepng_error_text(err));
        if (size > 64*1024*1024) fail("asset exceeds 64 MiB");
        uint64_t resident = size;
        if (program) {
            if (size<28 || data[0]!=0x60 || data[1]!=0x1a) fail("invalid TOS program");
            uint64_t td = (uint64_t)read32(data+2)+read32(data+6);
            if (28+td+read32(data+14)>size) fail("truncated TOS program");
            resident = 256+td+read32(data+10);
        }
        size_t bytes = packed_size(data,size);
        ram += resident;
        disk += size;
        packed += bytes;
        ++files;
        printf("%s ram=%llu disk=%zu raidpack=%zu\n",argv[i],(unsigned long long)resident,size,bytes);
        free(data);
    }
    if (!files) fail("expected at least one asset");
    ram += reserve;
    printf("Total ram=%llu disk=%llu raidpack=%llu reserve=%u\n",ram,disk,packed,reserve);
    if (limit && ram > limit) {
        fprintf(stderr,"RAM budget exceeded by %llu bytes\n",ram-limit);
        return 2;
    }
    if (limit) printf("Free bytes: %llu\n",limit-ram);
    return 0;
}
