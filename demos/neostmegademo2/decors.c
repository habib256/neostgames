// Construction des supports fixes, du lettrage et des tables de calcul.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <assert.h>
#include "spectacle.h"
static Art d;
static W mot(int n){return (W)((n&255)<<8 | ((n>>8)&255));}
static void point(W *p,int x,int c){
    p+=4*(x>>4);
    for(int i=0;i<4;i++)if(c>>i&1)p[i]|=mot(32768>>(x&15));
}
static const U alphabet[][7]={
 {14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,6,8,16,31},
 {30,1,1,14,1,1,30},{2,6,10,18,31,2,2},{31,16,16,30,1,1,30},
 {14,16,16,30,17,17,14},{31,1,2,4,8,8,8},{14,17,17,14,17,17,14},
 {14,17,17,15,1,1,14},{14,17,17,31,17,17,17},{30,17,17,30,17,17,30},
 {15,16,16,16,16,16,15},{30,17,17,17,17,17,30},{31,16,16,30,16,16,31},
 {31,16,16,30,16,16,16},{15,16,16,23,17,17,15},{17,17,17,31,17,17,17},
 {31,4,4,4,4,4,31},{7,2,2,2,2,18,12},{17,18,20,24,20,18,17},
 {16,16,16,16,16,16,31},{17,27,21,21,17,17,17},{17,25,25,21,19,19,17},
 {14,17,17,17,17,17,14},{30,17,17,30,16,16,16},{14,17,17,17,21,18,13},
 {30,17,17,30,20,18,17},{15,16,16,14,1,1,30},{31,4,4,4,4,4,4},
 {17,17,17,17,17,17,14},{17,17,17,17,17,10,4},{17,17,17,21,21,21,10},
 {17,17,10,4,10,17,17},{17,17,10,4,4,4,4},{31,1,2,4,8,16,31}};
static int glyphe(int x,int y){
    x-=32+(70-y)/4;y-=8;
    if(x<0||x>=240||y<0||y>=63||x%48>=41)return 0;
    int c="NEOST"[x/48]-32;
    return (d.lettres[c][y/9]>>(4-(x%48)/9))&1;
}
static void relief(void){
    for(int y=0;y<80;y++)for(int x=0;x<320;x++){
        int c=glyphe(x-4,y-5)?6:0;
        if(glyphe(x,y)){
            c=y<38?12+(y-8)/10:8+(y-38)/8;
            if(!glyphe(x+2,y+2))c=7;
            if(!glyphe(x-2,y-2))c=15;
        }
        point(d.logo[y],x,c);
    }
    for(int y=0;y<16;y++)for(int x=0;x<16;x++){
        double u=(x-7.5)/8,v=(y-7.5)/8,r=u*u+v*v;
        if(r>1)continue;
        int c=r>.8?7: v<-.35?13:v<-.05?12:v<.2?8:v<.5?9:10;
        if((x-5)*(x-5)+(y-4)*(y-4)<6)c=15;
        for(int p=0;p<16;p++){
            int t=p+x;
            W *m=d.bille[p][y][t/16];
            m[4]|=mot(32768>>(t&15));
            point(m,t&15,c);
        }
    }
}
static void fonds(void){
    int pal[]={0x000,0x011,0x012,0x014,0x126,0x246,0x212,0x422,
               0x620,0x741,0x753,0x776,0x333,0x444,0x655,0x766};
    for(int y=0;y<200;y++)for(int x=0;x<320;x++){
        int r=getchar(),g=getchar(),b=getchar(),mini=1000000,idx=0;
        assert(b>=0);
        for(int i=0;i<16;i++){
            int dr=r-36*(pal[i]>>8),dg=g-36*((pal[i]>>4)&7),db=b-36*(pal[i]&7);
            int err=2*dr*dr+3*dg*dg+db*db;
            if(err<mini){mini=err;idx=i;}
        }
        point(d.decors[y],x,idx);
        int dx=x-125,dy=y-100;
        double rayon=hypot(dx,dy),a=atan2(dy,dx);
        int c=(x>=16&&x<304&&y>=10&&y<190)?5:0;
        if(x>23&&x<296&&y>16&&y<184)c=1;
        if(rayon<90)c=6;
        if(rayon<84)c=2+((int)(rayon/3)&1);
        if(rayon<82&&rayon>23 && (int)(a*28+90)%11==0)c=4;
        if(rayon<22)c=12+(int)(2+2*sin(3*a))%4;
        if(rayon<11)c=5;
        if(rayon<7)c=1;
        if(x>225&&x<280&&y>34&&y<167)c=(x%8<3?6:5);
        for(int i=0;i<4;i++)if(hypot(x-(i%2?287:32),y-(i/2?175:25))<4)c=13;
        point(d.disque[y],x,c);
        double h=hypot((x-160)*.78,y-90);
        c=h<48?11:h<82?10:h<110?9:8;
        if(y>167)c=y<173?6:5;
        if(x<31||x>288||y<14+10*cos(x*.095))c=5+(int)(1.5+1.49*cos(x*.46));
        point(d.ombre[y],x,c);
    }
}
int main(void){
    for(int i=0;i<36;i++)memcpy(d.lettres[(i<10?48+i:55+i)-32],alphabet[i],7);
    for(int i=0;i<256;i++){
        d.sin[i]=lround(127*sin(i*M_PI/128));
        for(int j=0;j<8;j++){
            point(d.paires[0][i],j,j<4?i>>4:i&15);
            point(d.paires[1][i],j+8,j<4?i>>4:i&15);
        }
    }
    for(int y=0;y<64;y++)for(int x=0;x<64;x++){
        int u=x&31,v=y&31;
        int c=2+(x/32^y/32);
        if((u>6&&u<10&&v<=23)||(v>21&&v<25&&u>=7))c=10;
        if((u==9&&v<23)||(v==22&&u>8))c=11;
        if((u==15||u==18)&&v<18)c=4;
        if(hypot(u-8,v-23)<6)c=13;
        if(hypot(u-8,v-23)<4)c=8;
        if(hypot(u-8,v-23)<2)c=0;
        d.cuivre[y*64+x]=c;
        double r=hypot(x-32,y-32);
        if(!(x&1)&&!(y&1))
            d.goutte[y/2*32+x/2]=mot(r>=32?0:fmin(180,12000/(r*r+36)-11));
    }
    for(int z=-900;z<=900;z++)
        d.reflet[900+z]=z>14?15:z>5?14:z>0?12:z> -4?6:z> -14?9:11;
    for(int y=0;y<40;y++)for(int x=0;x<40;x++){
        double dx=2*x-40,dy=2*y-40,r=hypot(dx,dy)/40;
        double k=r>=1?1:.4+.54*pow(r,4);
        int a=lround(dx*k),b=lround(dy*k);
        // Le centre horizontal est ajouté à la volée avant de choisir le plan.
        d.loupe[y*40+x][0]=mot(a==dx&&b==dy?0x4000:a);
        d.loupe[y*40+x][1]=mot(b*160);
    }
    relief();
fonds();
    FILE *f=fopen("out/clavier","rb");assert(f);
    assert(fread(d.touches,1,768,f)==768 && fread(d.voix,1,768,f)==768);
    fclose(f);
    return fwrite(&d,1,sizeof d,stdout)!=sizeof d;
}
