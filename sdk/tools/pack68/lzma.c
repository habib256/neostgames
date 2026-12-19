// LZMA1 brut, lc=3 lp=0 pb=2, dictionnaire nominal de 64 Mio.
// LzmaDecode réutilise la sortie comme dictionnaire, sans allocation système.
#include "LzmaDec.h"
typedef struct { ISzAlloc api; UInt16 probs[8192]; } Workspace;
static void *reserve(ISzAllocPtr a, size_t n) {
    Workspace *w=(Workspace *)a;
    return n<=sizeof(w->probs) ? w->probs : NULL;
}
static void release(ISzAllocPtr a, void *p) { (void)a; (void)p; }
void *memcpy(void *dst,const void *src,size_t n) {
    Byte *d=dst;
    const Byte *s=src;
    while(n--) *d++=*s++;
    return dst;
}
int unpack(const Byte *src, Byte *dst, SizeT n, SizeT size) {
    Workspace w;
    w.api.Alloc=reserve;
    w.api.Free=release;
    const Byte props[]={0x5d,0,0,0,4};
    ELzmaStatus status;
    SizeT written=size, read=n;
    int err=LzmaDecode(dst,&written,src,&read,props,5,LZMA_FINISH_END,&status,&w.api);
    return err || status!=LZMA_STATUS_FINISHED_WITH_MARK || written!=size || read!=n;
}
