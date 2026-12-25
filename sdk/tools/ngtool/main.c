#ifndef _WIN32
#define _POSIX_C_SOURCE 200809L
#endif
#include "vendor/lodepng.h"
#include "manifest.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#else
#include <unistd.h>
#include <sys/stat.h>
#endif

void fail(const char *msg)
{
    fprintf(stderr, "ngtool: %s\n", msg);
    exit(EXIT_FAILURE);
}

static void usage(void)
{
    puts("NGTool " NGTOOL_VERSION "\n"
         "  ngtool --version\n"
         "  ngtool image input.png -o output.bin\n"
         "  ngtool sprite input.png [--shifts 8|16] [--format masked|sparse] -o output.bin\n"
         "  ngtool palette input.png [--target st|ste] -o output.pal\n"
         "  ngtool anim input.png --frame WxH [--first N] [--count N] [--pivot X,Y]\n"
         "      [--mirror] [--rotate DEG] [--steps N] [--trim] [sprite options] -o output.nga\n"
         "  ngtool budget [--ram BYTES] [--reserve BYTES] [--prg game.prg] [assets...]\n"
         "  ngtool budget --transition manifest.txt FROM TO [--screens N] [--audio N] [--stack N] [--scratch N]\n"
         "  ngtool manifest manifest.txt --format asm|c -o output\n"
         "  ngtool cutscene script.txt --manifest assets.txt --scene BIT -o scene.ngc\n"
         "  ngtool audit manifest.txt replay1.log [replay2.log ...]\n"
         "  ngtool bounds input.nga -o output.ngd\n"
         "  ngtool phases input.nga [--frame N]\n"
         "  ngtool sequence steps.txt --anim input.nga [--loop] -o output.ngs\n"
         "  ngtool fx steps.txt -o output.ngf\n"
         "  ngtool sample input.wav --rate HZ -o output.ngp\n"
         "  ngtool bank NAME=path [NAME=path ...] -o scene.ngb\n"
         "  ngtool verify-bank scene.ngb NAME=path [NAME=path ...]\n"
         "  ngtool inspect input.png|program.prg|bank.nga|scene.ngb|sample.ngp");
}

/* Refuser les dimensions excessives avant toute décompression. */
static Image decode(const uint8_t *src, size_t size)
{
    Image img = {0};
    LodePNGState state;
    lodepng_state_init(&state);
    state.decoder.color_convert = 0;
    unsigned err = lodepng_inspect(&img.width, &img.height, &state, src, size);
    if (err) fail(lodepng_error_text(err));
    if (state.info_png.color.colortype != LCT_PALETTE)
        fail("expected an indexed PNG");
    if (img.width > 4096 || img.height > 4096) fail("PNG exceeds 4096 x 4096");
    uint8_t *raw = NULL;
    err = lodepng_decode(&raw, &img.width, &img.height, &state, src, size);
    if (err) fail(lodepng_error_text(err));
    LodePNGColorMode *color = &state.info_png.color;
    img.colors = color->palettesize > 16 ? 16 : (unsigned)color->palettesize;
    memcpy(img.rgba, color->palette, 4*img.colors);
    size_t n = (size_t)img.width*img.height;
    img.pixels = malloc(n);
    if (!img.pixels) fail("out of memory");
    unsigned depth = color->bitdepth;
    for (size_t i = 0; i < n; ++i) {
        size_t bit = i*depth;
        unsigned index = (raw[bit/8] >> (8-depth-bit%8)) & ((1u<<depth)-1);
        if (index >= color->palettesize) fail("pixel outside palette");
        unsigned alpha = color->palette[4*index+3];
        if (alpha && index >= 16) fail("opaque index above 15");
        if (alpha && alpha != 255) fail("partial transparency is unsupported");
        img.pixels[i] = alpha ? index : 255;
    }
    free(raw);
    lodepng_state_cleanup(&state);
    return img;
}

/* Publier seulement après fermeture réussie, dans le même répertoire. */
static void save(const char *path, Bank bank)
{
    char *tmp = malloc(strlen(path)+32);
    if (!tmp) fail("out of memory");
#ifdef _WIN32
    sprintf(tmp, "%s.%lu.tmp", path, (unsigned long)GetCurrentProcessId());
    FILE *f = fopen(tmp, "wbx");
#else
    sprintf(tmp, "%s.XXXXXX", path);
    int fd = mkstemp(tmp);
    FILE *f = fd < 0 ? NULL : fdopen(fd, "wb");
    if (fd >= 0 && !f) { close(fd); remove(tmp); }
#endif
    if (!f) fail("cannot create temporary output");
    int ok = fwrite(bank.data, 1, bank.size, f) == bank.size;
    if (fclose(f)) ok = 0;
#ifdef _WIN32
    if (ok) ok = MoveFileExA(tmp, path, MOVEFILE_REPLACE_EXISTING);
#else
    if (ok) ok = rename(tmp, path) == 0;
#endif
    if (!ok) { remove(tmp); fail("cannot write output"); }
    free(tmp);
}

/* Éviter de remplacer la source via un autre chemin vers le même fichier. */
int same_file(const char *a, const char *b)
{
#ifdef _WIN32
    BY_HANDLE_FILE_INFORMATION info[2];
    for (int i = 0; i < 2; ++i) {
        HANDLE h = CreateFileA(i ? b : a, 0, FILE_SHARE_READ | FILE_SHARE_WRITE |
                               FILE_SHARE_DELETE, NULL, OPEN_EXISTING, 0, NULL);
        if (h == INVALID_HANDLE_VALUE) return 0;
        int ok = GetFileInformationByHandle(h, &info[i]);
        CloseHandle(h);
        if (!ok) fail("cannot identify file");
    }
    return info[0].dwVolumeSerialNumber == info[1].dwVolumeSerialNumber &&
           info[0].nFileIndexHigh == info[1].nFileIndexHigh &&
           info[0].nFileIndexLow == info[1].nFileIndexLow;
#else
    struct stat src, dst;
    return stat(a,&src) == 0 && stat(b,&dst) == 0 &&
           src.st_dev == dst.st_dev && src.st_ino == dst.st_ino;
#endif
}

static uint32_t be32(const uint8_t *p)
{
    return (uint32_t)p[0]<<24 | (uint32_t)p[1]<<16 | (unsigned)p[2]<<8 | p[3];
}

int main(int argc, char **argv)
{
    if (argc == 2 && !strcmp(argv[1],"--version")) { puts("NGTool " NGTOOL_VERSION); return 0; }
    if (argc == 2 && !strcmp(argv[1],"--help")) { usage(); return 0; }
    if (argc < 3) { usage(); return 1; }
    if (!strcmp(argv[1],"phases")) {
        if (argc!=3 && (argc!=5 || strcmp(argv[3],"--frame")))
            fail("expected phases input.nga [--frame N]");
        report_phases(argv[2],argc==5 ? number(argv[4],65534) : UINT32_MAX);
        return 0;
    }
    int bounds = !strcmp(argv[1],"bounds"), seq = !strcmp(argv[1],"sequence");
    if (bounds || seq || !strcmp(argv[1],"fx")) {
        const char *animation = NULL, *dst = NULL;
        int loop = 0;
        for (int i=3; i<argc; ++i) {
            if (seq && !strcmp(argv[i],"--loop")) loop = 1;
            else if (i+1<argc && !strcmp(argv[i],"-o") && !dst) dst = argv[++i];
            else if (seq && i+1<argc && !strcmp(argv[i],"--anim") && !animation) animation = argv[++i];
            else fail("unexpected option");
        }
        if (!dst || !*dst || same_file(dst,argv[2]) || (animation && same_file(dst,animation)))
            fail("expected distinct output (-o)");
        Bank result = bounds ? visible_rects(argv[2]) : timeline(argv[2],animation,loop,!seq);
        save(dst,result);
        printf("Output: %zu bytes\n",result.size);
        free(result.data);
        return 0;
    }
    if (!strcmp(argv[1],"cutscene")) {
        if (argc!=9 || strcmp(argv[3],"--manifest") || strcmp(argv[5],"--scene") || strcmp(argv[7],"-o"))
            fail("expected cutscene script --manifest assets --scene BIT -o output");
        Bank result = compile_scene(argv[2],argv[4],number(argv[6],UINT32_MAX),argv[8]);
        save(argv[8],result);
        free(result.data);
        return 0;
    }
    if (!strcmp(argv[1],"manifest")) {
        if (argc!=7 || strcmp(argv[3],"--format") || strcmp(argv[5],"-o"))
            fail("expected manifest file --format asm|c -o output");
        Bank result = emit_manifest(argv[2],argv[6],argv[4]);
        save(argv[6],result);
        free(result.data);
        return 0;
    }
    if (!strcmp(argv[1],"audit")) return audit_manifest(argc,argv);
    if (!strcmp(argv[1],"verify-bank")) return verify_bank(argc,argv);
    if (!strcmp(argv[1],"budget")) return budget(argc,argv);
    if (!strcmp(argv[1],"bank")) {
        const char *path = NULL;
        Bank b = make_bank(argc,argv,&path);
        inspect_bank(b.data,b.size);
        save(path,b);
        free(b.data);
        return 0;
    }
    Animation a = {0};
    a.steps = 1;
    a.pivot_x = -1;
    int anim = !strcmp(argv[1],"anim");
    int audio = !strcmp(argv[1],"sample");
    unsigned rate = 0;
    int inspect = !strcmp(argv[1],"inspect");
    int sprite = anim || !strcmp(argv[1],"sprite");
    int palette = !strcmp(argv[1],"palette");
    if (!audio && !inspect && !sprite && !palette && strcmp(argv[1],"image")) fail("unknown command");
    Format format = sprite ? MASKED : palette ? PALETTE_ST : IMAGE;
    unsigned shifts = sprite ? 16 : 1;
    const char *output = NULL;
    for (int i = 3; i < argc;) {
        if (anim && !strcmp(argv[i],"--mirror")) { a.mirror = 1; ++i; continue; }
        if (anim && !strcmp(argv[i],"--trim")) { a.trim = 1; ++i; continue; }
        if (i+1 == argc || inspect) fail("unexpected or incomplete option");
        const char *opt = argv[i], *value = argv[i+1];
        i += 2;
        if (!strcmp(opt,"-o") && !output) output = value;
        else if (audio && !strcmp(opt,"--rate") && !rate) {
            rate = number(value,65535);
            if (!rate) fail("invalid rate");
        }
        else if (anim && !strcmp(opt,"--frame")) pair(value,'x',&a.width,&a.height);
        else if (anim && !strcmp(opt,"--pivot")) {
            unsigned x,y;
            pair(value,',',&x,&y);
            a.pivot_x = x;
            a.pivot_y = y;
        } else if (anim && !strcmp(opt,"--first")) a.first = number(value,65535);
        else if (anim && !strcmp(opt,"--count")) {
            a.count = number(value,65535);
            if (!a.count) fail("invalid count");
        } else if (anim && !strcmp(opt,"--steps")) a.steps = number(value,65535);
        else if (anim && !strcmp(opt,"--rotate")) {
            int neg = *value=='-';
            a.angle = (neg ? -1 : 1)*(int)number(value+neg,360);
        } else if (sprite && !strcmp(opt,"--shifts")) {
            if (!strcmp(value,"8")) shifts = 8;
            else if (!strcmp(value,"16")) shifts = 16;
            else fail("expected 8 or 16 shifts");
        } else if (sprite && !strcmp(opt,"--format")) {
            if (!strcmp(value,"sparse")) format = SPARSE;
            else if (!strcmp(value,"masked")) format = MASKED;
            else fail("expected masked or sparse");
        } else if (palette && !strcmp(opt,"--target")) {
            if (!strcmp(value,"ste")) format = PALETTE_STE;
            else if (!strcmp(value,"st")) format = PALETTE_ST;
            else fail("expected st or ste");
        } else fail("unknown option");
    }
    if (!inspect && (!output || !*output || same_file(argv[2],output))) fail("expected distinct output (-o)");
    uint8_t *src = NULL;
    size_t size = 0;
    unsigned err = lodepng_load_file(&src, &size, argv[2]);
    if (err) fail(lodepng_error_text(err));
    if (audio) {
        Bank b = sample(src,size,rate);
        inspect_sample(b.data,b.size);
        save(output,b);
        free(b.data);
        free(src);
        return 0;
    }
    if (inspect && size >= 4 && !memcmp(src,"NGP1",4)) {
        inspect_sample(src,size);
        free(src);
        return 0;
    }
    if (inspect && size >= 4 && !memcmp(src,"NGB1",4)) {
        inspect_bank(src,size);
        free(src);
        return 0;
    }
    if (inspect && size >= 16 && !memcmp(src,"NGA1",4)) {
        unsigned n = be32(src+4)>>16, w = be32(src+4)&65535, h = be32(src+8)>>16;
        unsigned x = be32(src+8)&65535, y = be32(src+12)>>16;
        validate_anim(src,size,NULL);
        printf("NGA1: frames=%u size=%ux%u pivot=%u,%u shifts=%u format=%s bytes=%zu\n",
               n,w,h,x,y,src[14],src[15] ? "sparse" : "masked",size);
        free(src);
        return 0;
    }
    if (inspect && size >= 28 && src[0] == 0x60 && src[1] == 0x1a) {
        uint32_t t = be32(src+2), d = be32(src+6), b = be32(src+10), s = be32(src+14);
        if (28ULL+t+d+s > size) fail("truncated TOS program");
        printf("TOS: text=%u data=%u bss=%u symbols=%u bytes\n", t,d,b,s);
        free(src);
        return 0;
    }
    Image img = decode(src,size);
    free(src);
    printf("Indexed PNG: %u x %u, %u palette slots\n",img.width,img.height,img.colors);
    if (!inspect) {
        if (!palette && img.width%16) fail("width must be a multiple of 16");
        if (sprite && !anim && (img.width > 320 || img.height > 200)) fail("sprite exceeds 320 x 200");
        Bank bank = anim ? animate(&img,a,format,shifts) : convert(&img,format,shifts);
        if (!bank.data) fail("out of memory");
        if (!anim && format == SPARSE && bank.size > 65536) fail("sparse bank exceeds 64 KiB");
        save(output,bank);
        printf("Output: %zu bytes\n",bank.size);
        free(bank.data);
    }
    free(img.pixels);
    return 0;
}
