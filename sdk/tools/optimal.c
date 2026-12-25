/* RaidPack optimal sur l'hôte. Les distances coûtent toujours deux octets.
 * La plus longue copie suffit donc à représenter toutes les copies possibles
 * à une position, y compris les copies recouvrantes. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { WINDOW = 65535, STEP = 255, INF = 0x3fffffff };

static void *reserve(size_t n, size_t width) {
    void *p = calloc(n, width);
    if (!p) { fputs("Not enough memory\n", stderr); exit(1); }
    return p;
}

/* Tri des suffixes par doublement du préfixe. Le rang zéro est réservé
 * à la fin de chaîne. À la sortie, ramener les rangs aux indices de sa. */
static void suffixes(const uint8_t *s, int n, int *sa, int *rank) {
    int *tmp = reserve(n, sizeof(int)), *count = reserve(n+257, sizeof(int));
    int kinds = 256;
    for (int i=0; i<n; i++) { rank[i]=s[i]+1; sa[i]=i; }
    for (int width=1;; width*=2) {
        for (int shift=width;; shift=0) {
            int *from = shift ? sa : tmp, *to = shift ? tmp : sa;
            memset(count, 0, (kinds+1)*sizeof(int));
            for (int i=0; i<n; i++) count[i+shift<n ? rank[i+shift] : 0]++;
            for (int i=1; i<=kinds; i++) count[i]+=count[i-1];
            for (int i=n-1; i>=0; i--) {
                int j = from[i]+shift;
                to[--count[j<n ? rank[j] : 0]]=from[i];
            }
            if (!shift) break;
        }
        kinds=1;
        tmp[sa[0]]=1;
        for (int i=1; i<n; i++) {
            int x=sa[i-1], y=sa[i];
            if (rank[x]!=rank[y] ||
                (x+width<n ? rank[x+width] : 0)!=(y+width<n ? rank[y+width] : 0)) kinds++;
            tmp[y]=kinds;
        }
        if (kinds==n) break;
        memcpy(rank,tmp,n*sizeof(int));
    }
    for (int i=0; i<n; i++) rank[sa[i]]=i;
    free(count);
    free(tmp);
}

static int minimum(int a, int b) { return a<b ? a : b; }

/* Les voisins lexicographiques actifs maximisent le préfixe commun.
 * Un arbre contient les effectifs de la fenêtre, l'autre les minima des
 * préfixes communs de deux suffixes consécutifs (algorithme de Kasai). */
static int neighbour(const int *active, int leaf, int side, int base) {
    while (leaf>1) {
        if ((leaf&1)!=side && active[leaf^1]) {
            leaf^=1;
            while (leaf<base) {
                leaf=leaf*2+1-side;
                if (!active[leaf]) leaf^=1;
            }
            return leaf-base;
        }
        leaf/=2;
    }
    return -1;
}

static void matches(const uint8_t *s, int n, uint16_t *length, uint16_t *distance) {
    int base=1;
    while (base<n) base*=2;
    int *sa=reserve(n,sizeof(int)), *rank=reserve(n,sizeof(int));
    int *lcp=reserve(2*base,sizeof(int)), *active=reserve(2*base,sizeof(int));
    suffixes(s,n,sa,rank);
    int k=0;
    for (int i=0; i<n; i++) {
        int r=rank[i];
        if (!r) { k=0; continue; }
        int j=sa[r-1];
        while (i+k<n && j+k<n && s[i+k]==s[j+k]) k++;
        lcp[base+r]=k;
        if (k) k--;
    }
    for (int i=base-1; i; i--) lcp[i]=minimum(lcp[2*i],lcp[2*i+1]);
    for (int i=0; i<n; i++) {
        int r=rank[i];
        for (int side=0; side<2; side++) {
            int j=neighbour(active,base+r,side,base);
            if (j<0) continue;
            int a=base+(side ? r : j)+1, b=base+(side ? j : r)+1;
            int best=WINDOW;
            while (a<b) {
                if (a&1) best=minimum(best,lcp[a++]);
                if (b&1) best=minimum(best,lcp[--b]);
                a/=2; b/=2;
            }
            if (best>length[i]) {
                length[i]=(uint16_t)best;
                distance[i]=(uint16_t)(i-sa[j]);
            }
        }
        for (int j=base+r; j; j/=2) active[j]++;
        if (i>=WINDOW) for (int j=base+rank[i-WINDOW]; j; j/=2) active[j]--;
    }
    free(active); free(lcp); free(rank); free(sa);
}

typedef struct {
    int start, end, price, next, prev;
} Copy;

static void extension(int n) {
    if (n<0) return;
    while (n>=255) { putchar(255); n-=255; }
    putchar(n);
}

static void pack(const uint8_t *s, int n) {
    uint16_t *length=reserve(n+1,sizeof(uint16_t)), *distance=reserve(n+1,sizeof(uint16_t));
    if (n) matches(s,n,length,distance);
    Copy *copy=reserve(n+1,sizeof(Copy));
    int *previous=reserve(n+1,sizeof(int));
    int literal[STEP], price[STEP], head[STEP], tail[STEP];
    for (int r=0; r<STEP; r++) {
        price[r]=INF;
        head[r]=tail[r]=-1;
    }
    /* Une extension coûte floor((n+240)/255) octets pour n littéraux,
     * floor((n+236)/255) pour une copie. Regrouper les départs modulo
     * 255 rend la comparaison indépendante de la longueur du fichier. */
    for (int i=0; i<=n; i++) {
        if (i>=4 && length[i-4]>=4) {
            int j=i-4, r=j%STEP;
            /* La fin maximale ne recule jamais en décalant une copie
             * d'un octet. Éliminer les candidats dominés de chaque file. */
            while (tail[r]>=0 && copy[tail[r]].price>=copy[j].price)
                tail[r]=copy[tail[r]].prev;
            copy[j].prev=tail[r];
            copy[j].next=-1;
            if (tail[r]<0) head[r]=j;
            else copy[tail[r]].next=j;
            tail[r]=j;
        }
        int best=i ? INF : 0, cut=(i+236)%STEP;
        for (int r=0; r<STEP; r++) {
            int j=head[r];
            while (j>=0 && j+length[j]<i) j=copy[j].next;
            head[r]=j;
            if (j<0) { tail[r]=-1; continue; }
            copy[j].prev=-1;
            int v=copy[j].price+(i+236)/STEP-(r>cut);
            if (v<best) { best=v; previous[i]=j; }
        }
        int slot=i%STEP;
        if (best<INF && best-i-i/STEP<price[slot]) {
            price[slot]=best-i-i/STEP;
            literal[slot]=i;
        }
        if (i<n && length[i]<4) continue;
        best=INF;
        cut=(i+240)%STEP;
        for (int r=0; r<STEP; r++) {
            int v=price[r]-(r>cut);
            if (v<best) { best=v; copy[i].start=literal[r]; }
        }
        copy[i].price=best+i+(i+240)/STEP+3-i/STEP;
    }
    /* Remonter depuis le dernier jeton obligatoire, puis émettre à l'endroit. */
    int j=n;
    while (copy[j].start) {
        int end=copy[j].start, k=previous[end];
        copy[k].end=end;
        copy[k].next=j;
        j=k;
    }
    for (;;) {
        int raw=j-copy[j].start, len=j==n ? 0 : copy[j].end-j-4;
        putchar(minimum(raw,15)*16+minimum(len,15));
        extension(raw-15);
        fwrite(s+copy[j].start,1,raw,stdout);
        if (j==n) break;
        putchar(distance[j]>>8);
        putchar(distance[j]&255);
        extension(len-15);
        j=copy[j].next;
    }
    free(previous); free(copy); free(distance); free(length);
}

int main(void) {
    int n=0, cap=65536;
    uint8_t *s=reserve(cap,1);
    for (;;) {
        int read=(int)fread(s+n,1,cap-n,stdin);
        if (!read) break;
        n+=read;
        if (n==cap) {
            if (cap>=1<<27) { fputs("Input too large\n",stderr); return 1; }
            cap*=2;
            uint8_t *next=realloc(s,cap);
            if (!next) return 1;
            s=next;
        }
    }
    if (ferror(stdin)) return 1;
    pack(s,n);
    free(s);
    return fflush(stdout)==EOF;
}
