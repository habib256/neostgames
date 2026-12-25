/* Compresseur de construction. Dictionnaire sur 64 Kio, calcul du coût
 * du suffixe en bits puis deux codes canoniques par tranche. Les codes
 * bornés permettent au 68000 de décoder sans descendre dans un arbre. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { T = 16384, N = 1 << 16, MAX = 1024, NS = 288, ND = 32, L = 10, D = 8 };
static int head[N], cost[T+1], slot[N+1];
static int length[T], distance[T], base[ND], extra[ND];
static uint8_t input[N+T+4];
typedef struct {
    int count[NS], size[NS], bits[NS];
} Codes;
static Codes lit, dist;
static unsigned bits, buffered;

static void put16(unsigned n) { putchar((n >> 8) & 255); putchar(n & 255); }
static void putbits(unsigned v, unsigned n) {
    bits = (bits << n) | v;
    buffered += n;
    if (buffered >= 16) {
        buffered -= 16;
        put16(bits >> buffered);
    }
}
static void emit(Codes *a, int i) { putbits(a->bits[i], a->size[i]); }

/* Tenir les tables dans 5 Kio. Fusionner d'abord les deux sous-arbres
 * légers. Si la profondeur dépasse la limite, relever les poids rares. */
static void tree(Codes *a, int n, int limit) {
    int freq[2*NS], up[2*NS], at[NS];
    int total = 0;
    for (int i=0; i<n; i++) if (a->count[i]) at[total++] = i;
    if (total < 2) {
        if (!total) at[total++] = 0;
        at[1] = !at[0];
        total = 2;
    }
    for (int scale=0;; scale++) {
        for (int j=0; j<total; j++) freq[j] = (a->count[at[j]] > 1+scale ? a->count[at[j]] : 1+scale);
        for (int j=total; j<2*total-1; j++) {
            int u=-1, v=-1;
            for (int k=0; k<j; k++) if (freq[k] > 0) {
                if (u < 0 || freq[k] < freq[u]) { v=u; u=k; }
                else if (v < 0 || freq[k] < freq[v]) v=k;
            }
            up[u]=up[v]=j;
            freq[j]=freq[u]+freq[v];
            freq[u]=freq[v]=0;
        }
        for (int i=0; i<n; i++) a->size[i]=limit+1;
        int j=0;
        for (; j<total; j++) {
            int k=j, b=0;
            while (k<2*total-2) { k=up[k]; b++; }
            if (b>limit) break;
            a->size[at[j]]=b;
        }
        if (j==total) break;
    }
}
static void header(Codes *a, int n, int limit) {
    for (int i=0; i<n; i+=4) {
        unsigned v=0;
        for (int k=0; k<4; k++) {
            int b=a->size[i+k];
            v = (v<<4) | (b>limit ? 0 : b);
        }
        put16(v);
    }
    unsigned code=0;
    for (int b=1; b<=limit; b++) {
        for (int i=0; i<n; i++) if (a->size[i]==b) {
            a->bits[i]=code++;
        }
        code*=2;
    }
}

/* Les positions du tampon glissant sont relatives au début de la tranche.
 * Le calcul inverse consulte les maillons du début à la fin, sans modifier
 * le dictionnaire. */
static int chain[N+T];
static void parse(int start, int end, int depth) {
    cost[end-start]=0;
    for (int i=end-1; i>=start; i--) {
        int p=i-start, best=cost[p+1]+lit.size[input[i]];
        int limit=end-i < MAX ? end-i : MAX;
        length[p]=1;
        int longest=2, left=depth;
        for (int j=chain[i]; j>=0 && i-j<N && left-- && longest<limit; j=chain[j]) {
            if (input[i+longest]!=input[j+longest]) continue;
            int k=0;
            while (k<limit && input[j+k]==input[i+k]) k++;
            if (k<=longest) continue;
            int s=slot[i-j], fixed=dist.size[s]+extra[s];
            for (int z=longest+1; z<=k; z++) {
                int t=slot[z-2];
                int v=fixed+lit.size[256+t]+extra[t]+cost[p+z];
                if (v<best) {
                    best=v;
                    length[p]=z;
                    distance[p]=i-j;
                }
            }
            longest=k;
        }
        cost[p]=best;
    }
    memset(lit.count, 0, sizeof lit.count);
    memset(dist.count, 0, sizeof dist.count);
    for (int p=0; p<end-start; p+=length[p]) {
        if (length[p]==1) lit.count[input[start+p]]++;
        else {
            lit.count[256+slot[length[p]-2]]++;
            dist.count[slot[distance[p]]]++;
        }
    }
}

/* Le mode approfondi garde le meilleur découpage de chaque tranche,
 * y compris celui du mode normal. Les références ne dépendent que
 * des octets décomprimés, donc ces choix restent indépendants. */
static int select_parse(int start, int end, int deep) {
    static int best_length[T], best_distance[T];
    static Codes best_lit, best_dist;
    int best=0;
    for (int attempt=0; attempt<=deep; attempt++) {
        for (int i=0; i<NS; i++) lit.size[i]=i<256 ? 8 : 5;
        for (int i=0; i<ND; i++) dist.size[i]=5;
        for (int pass=0; pass<(attempt ? 7 : 3); pass++) {
            parse(start,end,attempt ? 512 : 96);
            tree(&lit,NS,L);
            tree(&dist,ND,D);
            if (!attempt && pass<2) continue;
            int size=(NS+ND)*4+16;
            for (int i=0; i<NS; i++) {
                size+=lit.count[i]*lit.size[i];
                if (i>=256) size+=lit.count[i]*extra[i-256];
            }
            for (int i=0; i<ND; i++) size+=dist.count[i]*(dist.size[i]+extra[i]);
            if (!deep) return size;
            if (best && size>=best) continue;
            best=size;
            best_lit=lit;
            best_dist=dist;
            memcpy(best_length,length,sizeof length);
            memcpy(best_distance,distance,sizeof distance);
        }
    }
    lit=best_lit;
    dist=best_dist;
    memcpy(length,best_length,sizeof length);
    memcpy(distance,best_distance,sizeof distance);
    return best;
}

int main(int argc, char **argv) {
    int deep=argc==2 && !strcmp(argv[1],"--deep");
    if (argc!=1 && !deep) return 2;
    int pos=1;
    for (int i=0; i<ND; i++) {
        base[i]=pos;
        extra[i]=i<4 ? 0 : (i/2)-1;
        for (int j=0; j<(1<<extra[i]); j++) slot[pos++]=i;
    }
    int start=0;
    for (;;) {
        int read=(int)fread(input+start,1,T,stdin);
        if (!read) break;
        int end=start+read;
        memset(head, -1, sizeof head);
        input[end]=input[end+1]=0;
        for (int i=0; i<end; i++) {
            unsigned h=(((input[i]*317u+input[i+1])*317u)+input[i+2]) & (N-1);
            chain[i]=head[h];
            head[h]=i;
        }
        int size=select_parse(start,end,deep);
        /* Signaler le stockage brut avec le bit fort. L'expansion est ainsi
         * bornée à un mot par tranche, même sur une image incompressible. */
        put16(size>=8*read ? read|32768 : read);
        if (size>=8*read) {
            if (fwrite(input+start,1,read,stdout)!=(size_t)read) return 1;
            if (read&1) putchar(0);
        } else {
            header(&lit,NS,L);
            header(&dist,ND,D);
            for (int p=0; p<read; p+=length[p]) {
                if (length[p]==1) emit(&lit,input[start+p]);
                else {
                    int l=length[p]-2, d=distance[p], t=slot[l], s=slot[d];
                    emit(&lit,256+t);
                    putbits(l-base[t],extra[t]);
                    emit(&dist,s);
                    putbits(d-base[s],extra[s]);
                }
            }
            if (buffered) putbits(0,16-buffered);
            put16(0);
        }
        start=end<N ? end : N;
        memmove(input,input+end-start,start);
    }
    put16(0);
    return ferror(stdin) || ferror(stdout);
}
