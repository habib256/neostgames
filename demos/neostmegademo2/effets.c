// Moteurs temps réel. Toutes les coordonnées sont des pixels ST.
// Un seul exemplaire des ressources graphiques pour les trois écrans.
#include "spectacle.h"
typedef struct {U *e; const Art *a; U *temp; int t;} Vue;
extern void bande(void *,int,int,int,int,int);
extern void remplit(void *,int,int,int,int,int,int,int);
extern void initialise(void *,long);
extern void copie(void *,const void *,int);
extern void decale(void *,const void *,int);
extern void calque(void *,const void *,int);
extern void dilate(void *,const void *,const void *);
extern void depot(W *,const W *);
extern void boule(void *,const void *);
extern void matrice(U *,const U *,int,int,int,int);
static inline int onde(Vue *v,int p){return v->a->sin[p&255];}
static inline int osc(Vue *v,int p,int r){return (onde(v,p)*r)>>7;}
static inline int absint(int x){return x<0?-x:x;}
static inline int borne(int x,int a,int b){return x<a?a:x>b?b:x;}
static inline void boite(Vue *v,int x,int y,int w,int h,int c){
    bande(v->e,x,x+w,y,y+h,c);
}
static inline void trait(Vue *v,int y,int b,int x,int u,int l,int c){
    if(y>=b||b<=0||y>=200)return;
    remplit(v->e,y,b,x,x+l,u,u+l,c);
}
static inline void ligne(Vue *v,int x,int y,int u,int b,int l,int c){
    if(y>b){int k=y;y=b;b=k;k=x;x=u;u=k;}
    if(y==b){boite(v,x<u?x:u,y,absint(u-x)+l,l,c);return;}
    trait(v,y,b+1,x,u,l,c);
}
static inline void point(Vue *v,int x,int y,int r){
    boite(v,x-3*r,y,6*r+1,1,11);
    boite(v,x,y-3*r,1,6*r+1,11);
    boite(v,x-r,y-r,2*r+1,2*r+1,15);
}
static void texte(Vue *v,const char *s,int x,int y,int w,int h,int c){
    for(;*s;s++,x+=6*w){
        if(x>=320)break;
        if(x+5*w<0||*s==' ')continue;
        const U *g=v->a->lettres[*s-32];
        for(int j=0;j<7;j++){
            for(int i=0;i<5;i++){
                if(!(g[j]&(16>>i)))continue;
                int a=i;
                while(i<4 && (g[j]&(8>>i)))i++;
                boite(v,x+w*a,y+j*h,w*(i+1-a),h,c);
            }
        }
    }
}
static void piece(Vue *v,int retour){
    int t=retour?1535-v->t:v->t;
    int a=borne((t-250)/35,0,14),zoom=borne(t-900,0,635);
    if(!zoom)copie(v->e,v->a->decors,200);
    for(int y=zoom?0:35;y<(zoom?200:107);y++){
        if(!a)break;
        int source=y+((long)(69-y)*zoom>>10);
        int dx=osc(v,source*4-t,a);
        if(zoom)decale(v->e+y*160,v->a->decors[source],dx);
        else {
            decale(v->temp,v->a->decors[source],dx);
            for(int j=56;j<104;j+=4)*(long *)(v->e+y*160+j)=*(long *)(v->temp+j);
        }
    }
    int x=158+osc(v,t/3,23),y=68+osc(v,t/2,15);
    if(retour && t<570){
        int u=570-t;
        x=158+u/6;y=68+u/5;
        if(t<90)return;
    }
    if(t>840){
        int l=(t-840)/5;
        for(int j=0;j<10;j++){
            int h=6+j*5;
            if(h>l)break;
            int w=h*3/2;
            boite(v,158-w,68-h,2*w,1,3+j%3);
            boite(v,158-w,68+h,2*w,1,3+j%3);
            boite(v,158-w,68-h,1,2*h,4);
            boite(v,158+w,68-h,1,2*h,4);
        }
    }
    if(t>300||t%96<48)point(v,x,y,1+(t%24<5));
}
static void ville(Vue *v){
    int t=v->t;
    for(int y=0;y<8;y++)boite(v,0,15+y*12,320,12,1+y/2);
    int sx=230-(t>>4);
    for(int y=-28;y<28;y+=3){
        int r=28-y*y/30;
        boite(v,sx-r,64+y,2*r,2,11-(y+28)/16);
    }
    for(int j=0;j<3;j++){
        int pas=24+16*j,d=(t*(1<<j))>>1;
        int n=d/pas,x=-(d%pas);
        for(;x<320;n++,x+=pas){
            int h=56+j*38+(n*37+n/5*13+j*7)%46;
            int w=pas-3;
            boite(v,x,h,w,200-h,6-j/2);
            boite(v,x,h,w,2,12);
            boite(v,x+3,h-7,w/3,7,5);
            if(n&1)boite(v,x+w/2,h-15,1,16,13);
            if(j==0)continue;
            for(int l=0;l<4;l++){
                int a=h+7+l*9;
                if(a>196||a>h+3+36)break;
                if((n+l*3)%5 && t<1250+x/2+l*18)
                    boite(v,x+4,a,w-9,3,(n+l)%3?4:10);
            }
            boite(v,x+w-8,h+3,2,200-h,7);
        }
    }
    int x=158+osc(v,t/3,91);
    point(v,x,97-absint(osc(v,t*2,53)),3);
}
// Projection parallèle de chaque couche du boîtier. Les deux vecteurs
// tournent avec le même angle. Trois trapèzes couvrent le losange.
static void feuille(Vue *v,int y,int angle,int taille,int c){
    int a=angle&63;
    int l=(angle&64)?taille/3:taille,h=(angle&64)?taille:taille/3;
    int x=osc(v,a+64,l),u=osc(v,a,h);
    int p=osc(v,a,l)>>2,q=osc(v,a+64,h)>>2;
    int cx=160+osc(v,v->t/6,30);
    int haut=y-p-q,bas=y+p+q;
    int gauche=cx-x-u,droite=cx+x+u;
    int hautx=cx-x+u,basx=cx+x-u;
    int yg=y-p+q,yd=y+p-q;
    if(yg==haut||yd==haut){
        boite(v,gauche,haut,droite-gauche,bas-haut,c);
        boite(v,gauche,bas,droite-gauche,5,7);
        return;
    }
    int z=yg<yd?yg:yd,b=yg<yd?yd:yg;
    int r1=hautx+(int)((droite-hautx)*(z-haut)/(yd-haut));
    int l1=hautx+(int)((gauche-hautx)*(z-haut)/(yg-haut));
    int r2=basx+(int)((droite-basx)*(bas-b)/(bas-yd));
    int l2=basx+(int)((gauche-basx)*(bas-b)/(bas-yg));
    for(int k=5;k>=0;k-=5){
        int teinte=k?7:c;
        remplit(v->e,haut+k,z+k,hautx,hautx,l1,r1,teinte);
        if(z<b)remplit(v->e,z+k,b+k,l1,r1,l2,r2,teinte);
        remplit(v->e,b+k,bas+k,l2,r2,basx,basx,teinte);
    }
    for(int i=0;i<16;i++){
        int dx=(x*i)>>3,dy=(p*i)>>3;
        int xx=gauche+dx,yy=yg+dy;
        if(angle&64){xx=gauche+((u*i)>>3);yy=yg-((q*i)>>3);}
        boite(v,xx,yy,3,9,(i==(v->t/6)%16)?11:13);
    }
}
static void puce(Vue *v){
    int t=v->t,espace=6+((127-onde(v,t/3+64))*20>>7);
    int l=92+osc(v,t/4,29);
    for(int i=0;i<6;i++)boite(v,0,158+i*7,320,1,2+i%3);
    for(int i=1;i>=-1;i--)feuille(v,98+i*espace,t/3,l, i==1?8:i==0?4:6);
    point(v,160+osc(v,t,90),100+osc(v,t/2,38),2);
}
static void lecteur(Vue *v){
    int t=v->t;
    copie(v->e,v->a->disque,200);
    for(int i=0;i<8;i++){
        int a=t*3+i*32;
        int x=125+osc(v,a,74),y=100+osc(v,a+64,74);
        boite(v,x-2,y-2,5,5,i?10:15);
        boite(v,125+osc(v,a,17),100+osc(v,a+64,17),3,3,6);
    }
    int x=149+((t/48*29)%55);
    boite(v,x,91,280-x,17,7);
    boite(v,x,93,280-x,4,13);
    boite(v,x-5,86,17,28,6);
    boite(v,x-4,87,14,24,12);
    point(v,x,99,2);
    int w=borne(320-t,0,288);
    if(w>4){
        int x=w+16;
        boite(v,16,10,w,180,6);
        for(int i=0;i<8;i++)boite(v,x-3-i*2,11,2,178,7-i%3);
        boite(v,x-138,10,106,65,12);
        boite(v,x-136,11,100,60,13);
        boite(v,x-74,14,24,52,5);
        boite(v,x-72,16,20,48,1);
        boite(v,x-257,92,224,91,14);
        boite(v,x-257,92,224,14,4);
        for(int i=0;i<3;i++)boite(v,x-244,143+i*12,194,1,12);
        texte(v,"INSIDE THE ATARI",x-239,115,2,3,1);
        boite(v,x-28,161,9,16,1);
    }

    if(t>1040)for(int i=0;i<36;i++){
        int px=x+(i*5+t%5);
        boite(v,px,119+osc(v,t*2-i*6,14),4,((i+t/6)&1)?13:5,10+i%5);
    }
}
static void plans(Vue *v){
    int t=v->t,r=borne((1536-t)/4,0,90);
    for(int j=0;j<4;j++){
        int dx=osc(v,t/3+j*64,r)>>4,dy=osc(v,t/2+j*64,r/2);
        for(int y=0;y<200;y++){
            int u=y+dy;if(u<0||u>=200)continue;
            int k=dx;
            if(t>1330)k+=(y&8?1:-1)*((t-1330)/18);
            calque(v->e+y*160+2*j,v->a->decors[u]+j,k);
        }
    }
}
static void champ(Vue *v,int zoom){
    U *p=v->temp;
    int t=v->t;
    if(zoom){
        int a=osc(v,t/5,95)+t/5,r=12+osc(v,t/2,9);
        int dx=osc(v,a+64,r*8),dy=osc(v,a,r*8);
        int u=512-40*dx+25*dy,z=512-40*dy-25*dx;
        matrice(p,v->a->cuivre,u,z,dx,dy);
    }else{
        int sx[80];
        for(int x=0;x<80;x++)sx[x]=onde(v,t+x*3)+onde(v,x*7-t);
        for(int y=0;y<50;y++){
            int b=onde(v,y*8+t/2),k=y*5-t/2;
            for(int x=0;x<80;x++)*p++=((sx[x]+b+onde(v,k+x*4))>>5)&15;
        }
    }
    dilate(v->e,v->temp,v->a->paires);
}
// Pile des zones recouvertes, 16 lignes de deux groupes de 16 pixels.
// Dépiler dans l'ordre inverse préserve les intersections entre billes.
static void bob(Vue *v,int t,int efface){
    int x=150+osc(v,t*3,106)+osc(v,t*7,30);
    int y=92+osc(v,t*4,63)+osc(v,t*9,26);
    U *base=v->temp+y*160+(x>>4)*8;
    long *zone=(long *)(v->temp+33000L+256L*t);
    for(int j=0;j<16;j++){
        long *p=(long *)(base+160*j);
        for(int i=0;i<4;i++){
            if(efface)p[i]=*zone++;else *zone++=p[i];
        }
    }
    if(!efface)boule(base,v->a->bille[x&15]);
}
static void bobs(Vue *v,int lentille){
    int t=v->t;
    W *etat=(W *)(v->temp+32000);
    int cible=lentille?226:t<768?t/3:255-(t-768)/3;
    int n=etat[0];
    if(etat[1]!=0x424f){initialise(v->temp,0);n=0;}
    while(n>cible)bob(v,--n,1);
    while(n<cible)bob(v,n++,0);
    etat[0]=cible;etat[1]=0x424f;
    U *e=v->e;
    copie(e,v->temp,200);
    if(!lentille)return;

    int cx=(160+osc(v,t/3,102))&~1,cy=100+osc(v,t/2,56);
    const W *l=v->a->loupe[0];
    const U *milieu=v->temp+cy*160;
    for(int y=cy-40;y<cy+40;y+=2){
        W *sortie=(W *)(e+y*160);
        for(int x=cx-40;x<cx+40;x+=2,l+=2){
            if(l[0]==0x4000)continue;
            int a=cx+(short)l[0];
            const W *src=(const W *)(milieu+(short)l[1])+(a>>4)*4;
            int k=32768u>>(a&15);
            W *dest=sortie+(x>>4)*4;
            int masque=0xc000u>>(x&14);
            for(int i=0;i<4;i++){
                int c=(dest[i]&~masque)|((src[i]&k)?masque:0);
                dest[i]=dest[i+80]=c;
            }
        }
    }
    for(int i=0;i<64;i++)

        boite(v,cx+osc(v,i*4,40),cy+osc(v,i*4+64,40),2,2,i<28?12:15);
    if(t>1120){boite(v,80,74,160,50,5);texte(v,"YM2149",92,85,4,4,14);}
}
static void caoutchouc(Vue *v){
    int t=borne(v->t,0,1439),a=t/6;
    int lev=v->t>=1536?(v->t-1536)*2:0;
    for(int i=0;i<3;i++){
        int n=v->a->voix[a][i],y=30+i*65;
        for(int j=0;j<n;j++)boite(v,35+j*17,y,13,4,8+j/3);
    }
    for(int y=0;y<80;y++){
        int force=v->a->voix[a][y/27];
        int x=osc(v,t+y*3,10+force*2);
        int z=60+y+osc(v,t/2,22)+((y<40)?-lev:lev);
        if((unsigned)z<200)decale(v->e+160*z,v->a->logo[y],x);
    }
}
static void piano(Vue *v){
    int t=v->t,k=t/6;
    for(int n=0;n<24;n++){
        int x=16+n*12;
        boite(v,x,9,1,132,n%4?2:4);
        int c=14;
        for(int j=0;j<3;j++)if(v->a->touches[k][j]==n+1)c=9+j;
        boite(v,x,145+(c!=14?3:0),11,43,c);
        boite(v,x,187,11,4,7);
    }
    for(int i=0;i<16 && k+i<256;i++){
        for(int j=0;j<3;j++){
            int n=v->a->touches[k+i][j];
            if(n)boite(v,6+n*12,134-i*8+t%6,8,6,j==0?4:j==1?10:13);
        }
    }
    boite(v,12,140,296,2,11);
    for(int n=0;n<23;n++)if(n%7!=2&&n%7!=6){
        int r=borne((t-1320)*2,0,147);
        boite(v,24+n*12,144-r,7,26+r,0);
    }
}
static void pantin(Vue *v,int t,int d,int ombre){
    int x=144+osc(v,t/2,65)+d,y=113+osc(v,t*2,5)-d/2;
    int c=ombre?5:6,haut=ombre?5:13,or=ombre?5:9;
    for(int j=-1;j<=1;j+=2){
        int p=osc(v,t*2,14)*j;
        ligne(v,x+5*j,y+9,x+p,y+31,8,c);
        ligne(v,x+p,y+31,x+p*2,y+49,7,or);
        boite(v,x+p*2-3,y+49,18,6,c);
    }
    boite(v,x-13,y-25,30,40,c);
    boite(v,x-10,y-21,24,31,or);
    boite(v,x-11,y-54,29,25,c);
    boite(v,x-8,y-51,24,17,or);
    boite(v,x+6,y-48,6,6,haut);
    ligne(v,x,y-54,x-6,y-63,2,c);
    boite(v,x-8,y-66,6,6,haut);
    int a=osc(v,t/2,23);
    ligne(v,x,y-14,x-22,y-6,7,c);
    ligne(v,x-22,y-6,x-33,y-20+a,6,c);
    ligne(v,x+9,y-19,x+27,y-25+a/2,8,c);
    ligne(v,x+27,y-25+a/2,x+45,y-41+a,7,or);
    boite(v,x+43,y-46+a,10,10,c);
    boite(v,x+26,y-25+a/2,6,6,haut);
    if(!ombre)point(v,x+46+d,y-42+a-absint(osc(v,t/4,24)),2);
}
static void theatre(Vue *v){
    copie(v->e,v->a->ombre,200);
    pantin(v,v->t+12,31,1);
    pantin(v,v->t,0,0);
}
static void metal(Vue *v){
    int t=v->t;
    // Marge de 16 cases pour additionner les noyaux sans découpage.
    W *p=(W *)v->temp;
    initialise(p,0);
    for(int i=0;i<5;i++){
        int x=40+osc(v,t/2+i*51,24),y=25+osc(v,t+i*61,14);
        if(t>1240){
            int a=t-1240;
            x+=(8+16*i-x)*a/296;y+=(25-y)*a/296;
        }
        depot(p+y*112+x,v->a->goutte);
    }
    U *r=v->temp+19000,*q=r;
    const U *reflet=v->a->reflet+900;
    for(int y=0;y<50;y++){
        W *ligne=p+(16+y)*112+16;
        for(int x=0;x<80;x++){
            int h=ligne[x];
            *q++=h<12?1:h<16?13:reflet[h-(int)ligne[x-112]];
        }
    }
    dilate(v->e,r,v->a->paires);

}
static void espace(Vue *v){
    int t=v->t;
    int cx=160+osc(v,t/4,69),cy=100+osc(v,t/3,25);
    unsigned h=125;
    for(int i=1;i<300;i++){
        h=h*25173u+13849u;
        int z=16+((i*83-t)&255);
        int dx=(int)(h>>8)-128,dy=(h&255)-128;
        int x=cx+dx*115/z,y=cy+dy*82/z;
        if((unsigned)x>=320||(unsigned)y>=200)continue;
        int r=z<50?3:z<108?2:1;
        boite(v,x,y,r,r,11+r);
        if(z<48)ligne(v,x,y,x+dx/5,y+dy/6,1,15);
    }
    if(t>1200)for(int i=0;i<4;i++)point(v,(i&1)?309:10,(i&2)?190:9,3);
}
static void titre(Vue *v){
    int t=v->t;
    for(int i=1;i<=16;i++){
        int r=(i*8+(t>>1))%128;
        int x=r+r/3,y=r;
        int c=i&1?4:9;
        boite(v,160-x,100-y,2*x,2,c);boite(v,160-x,100+y,2*x,2,c);
        boite(v,160-x,100-y,2,2*y,c);boite(v,160+x,100-y,2,2*y,c);
    }
    int w=borne(t/2,1,160);
    boite(v,160-w,36,2*w,134,0);
    if(w==160){
        copie(v->e+40*160,v->a->logo,80);
        texte(v,"MEGADEMO",46,127,4,4,13);
        for(int i=0;i<2;i++){
            int y=borne((t-384)/5,0,85);
            boite(v,276+i*17,127-y,10,28+y*2,9);
            boite(v,278+i*17,127-y,3,28+y*2,11);
        }
    }
}
static void vague(Vue *v){
    static const char s[]="     NEOST MEGADEMO II   INSIDE THE ATARI   CODE ART AND MUSIC   VERHILLE ARNAUD   THANKS TO THE ST SCENE   SEE YOU SOON     ";
    int t=v->t;
    int pos=t/3;
    for(int i=0;i<27;i++){
        int k=(pos+i)/6;
        if(k>=(int)sizeof(s)-1)break;
        int x=i*12-((t*4)%12);
        int l=(pos+i)%6;if(l==5)continue;
        int dy=osc(v,t/2+i*5,34);
        const U *g=v->a->lettres[s[k]-32];
        for(int j=0;j<7;j++)if(g[j]&(16>>l)){
            int y=44+dy+j*16;
            boite(v,x,y+3,12,16,6);
            boite(v,x,y,12,13,8+((j+i/4+t/12)&3));
            boite(v,x,y,12,2,14);
        }
    }
    for(int j=0;j<2;j++){
        int y=j?192:4;
        boite(v,0,y,320,3,4);
        point(v,(t*2+j*160)%320,y,2);
    }
}
static const int dates[]={DATES};
static const W palettes[][16]={
 {0x001,0x011,0x012,0x034,0x176,0x112,0x223,0x345,0x421,0x632,0x752,0x775,0x345,0x467,0x677,0x777},
 {0x000,0x011,0x012,0x014,0x126,0x246,0x212,0x422,0x620,0x741,0x753,0x776,0x333,0x444,0x655,0x766},
 {0x001,0x103,0x215,0x327,0x557,0x102,0x213,0x334,0x514,0x733,0x753,0x776,0x437,0x657,0x677,0x777},
 {0x001,0x113,0x215,0x336,0x467,0x577,0x677,0x777,0x776,0x764,0x753,0x742,0x623,0x414,0x213,0x102},
 {0x001,0x012,0x023,0x034,0x156,0x111,0x322,0x543,0x521,0x731,0x753,0x775,0x345,0x467,0x677,0x777}};
__attribute__((section(".entree")))
int scene(U *e,int t,const Art *a,U *temp,W *pal){
    int s=0;while(s<FIN-1&&t>=dates[s+1])s++;
    Vue vue={e,a,temp,t-dates[s]},*v=&vue;
    int couleur=(s==VITRE||s==RETOUR||s==CALQUES)?1:s==RAM?2:s==PLASMA?3:s==OMBRE?4:0;
    int niveau=borne((v->t<dates[s+1]-t?v->t:dates[s+1]-t)/4,0,7);
    for(int i=0;i<16;i++){
        int c=palettes[couleur][s==PLASMA?(i+t/3)&15:i];
        if(niveau<7)c=((c>>8)*niveau/7<<8)|(((c>>4)&7)*niveau/7<<4)|((c&7)*niveau/7);
        pal[i]=c;
    }
    if(s!=BOBS && s!=LOUPE)((W *)(temp+32000))[1]=0;
    if(s!=CARTE&&s!=FDC&&s!=OMBRE&&s!=PLASMA&&s!=ZOOM&&s!=ETAIN&&s!=BOBS&&s!=LOUPE)
        initialise(e,0);
    pal[17]=(s==BORDS && v->t<288);
    if(pal[17]){
        // Le fond traverse les marges latérales, les étoiles restent en RAM vidéo.
        int amp=borne((288-v->t)/5,0,32);
        for(int i=0;i<110;i++){
            int u=onde(v,i*3+t*2)+onde(v,i*5-t*3);
            int k=(absint(u)*amp)>>9;
            pal[18+i]=palettes[3][k];
        }
    }
    if(s==BORDS||s==VAGUE){


        // 29 lignes avant la zone PAL habituelle, puis le bas ouvert.
        initialise(e+16000,0);
        for(int j=0;j<2;j++){
            v->e=e+(j?229L*160:0);
            for(int i=0;i<6;i++){
                int x=(v->t+i*57)%360-20;
                if(j)x=320-x;
                trait(v,0,29,x,x+(j?-29:29),12,8+i%4);
            }
            boite(v,0,j?0:27,320,2,4);
        }
        v->e=e+29*160;
    }
    switch(s){

    case VITRE:case RETOUR:piece(v,s==RETOUR);break;
    case RAM:ville(v);break;
    case CPU:puce(v);break;
    case FDC:lecteur(v);break;
    case CALQUES:plans(v);break;
    case PLASMA:case ZOOM:champ(v,s==ZOOM);break;
    case BOBS:case LOUPE:bobs(v,s==LOUPE);break;
    case YM:caoutchouc(v);break;
    case MIDI:piano(v);break;
    case OMBRE:theatre(v);break;
    case ETAIN:metal(v);break;
    case CIEL:espace(v);break;
    case BORDS:if(pal[17])espace(v);else titre(v);break;
    case VAGUE:vague(v);break;
    }
    return s;
}
