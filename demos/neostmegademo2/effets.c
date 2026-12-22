// Moteurs temps réel. Toutes les coordonnées sont des pixels ST.
// Un seul exemplaire des ressources graphiques pour les trois écrans.
#include "spectacle.h"
typedef struct {U *e; const Art *a; U *temp; int t;} Vue;
extern void bande(void *,int,int,int,int,int);
extern void remplit(void *,int,int,int,int,int,int,int);
extern void initialise(void *,long);
extern void copie(void *,const void *,int);
extern void acteur(void *,const void *,int);
extern void disque(void *,const void *,int);
extern void tete(void *,const void *,int);
extern void decale(void *,const void *,int);
extern void reflets(U *,const W *,const U *);
extern void depot(W *,const W *);
extern void boule(void *,const void *);
extern void matrice(U *,const U *,const W *);
extern void ondes(U *,const U *,const U *,const W *);
extern void agrandit(U *,const U *,const void *);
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
    int t=retour?1535-2*v->t:v->t;
    int a=borne((t-96)/35,0,14),zoom=borne(t-900,0,635);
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
        int a=570-t;
        x=158+a/6;y=68+a/5;
        if(t<90)return;
        point(v,x,y,2);
        return;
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
extern void decor(U *,const W *);
extern void panoramique(U *,const U *,int,int);
static void prepare(Vue *v,int f){
    W *etat=(W *)(v->temp+33000L);
    if(*etat!=0x6100+f){
        decor(v->temp,v->a->flux+v->a->index[f]);
        *etat=0x6100+f;
    }
}
// Les sept décalages de deux pixels sont répartis entre les trois
// pages. Seule la moitié invisible de chaque page reçoit les copies.
static void ville(Vue *v,W *page){
    int t=v->t;
    W *etat=(W *)(v->temp+33000L);
    U **phases=(U **)(v->temp+32000);
    if(*etat!=0x6100+F_VILLE){
        prepare(v,F_VILLE);
        phases[0]=v->temp+19200;
        for(int i=1;i<8;i++)phases[i]=0;
    }
    if(!*page || !phases[7]){
        copie(v->e,v->temp,200);
        *page=1;
        int n=1;
        while(n<8 && phases[n])n++;
        for(int j=0;j<3 && n<8;j++,n++){
            U *p=v->e+32000L+10240L*j;
            phases[n]=p;
            for(int y=0;y<64;y++){
                const W *src=(W *)(phases[0]+y*160);
                W *dest=(W *)(p+y*160);
                decale(dest,src,-2*n);
                for(int k=0;k<4;k++)dest[76+k]=(src[76+k]<<(2*n))|(src[k]>>(16-2*n));
            }
        }
        if(!phases[7])return;
    }
    for(int i=0;i<3;i++){
        int dx=i==0?t/2:i==1?160-(t*2)%160:t;
        dx%=160;
        int y=i*24;
        panoramique(v->e+19200+y*160,phases[dx&7]+160*y,i==2?16:24,dx>>3);
    }
    // Une impulsion parcourt les fenêtres, puis la mémoire s'éteint.
    copie(v->e+16000,v->temp+16000,19);
    int x=(t*2)%304;
    boite(v,x,113,16,2,13);
    point(v,x+7,113,1);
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
    remplit(v->e,haut,z,hautx,hautx,l1,r1,c);
    if(z<b)remplit(v->e,z,b,l1,r1,l2,r2,c);
    remplit(v->e,b,bas,l2,r2,basx,basx,c);
    if(c!=6)return;
    for(int i=0;i<16;i++){
        int dx=(x*i)>>3,dy=(p*i)>>3;
        int xx=gauche+dx,yy=yg+dy;
        if(angle&64){xx=gauche+((u*i)>>3);yy=yg-((q*i)>>3);}
        boite(v,xx,yy,3,9,(i==(v->t/6)%16)?11:13);
    }
}
static void puce(Vue *v){
    int detail=v->t<336 || v->t>=1200;
    prepare(v,detail?F_BOITIER:F_CPU);
    if(detail){
        W *ind=(W *)(v->e+65044L);
        if(*ind!=0x6800){
            copie(v->e,v->temp,200);
            *ind=0x6800;
        }
        int k=(v->t/2)&31;
        for(int j=0;j<2;j++){
            int y=j?130:41;
            copie(v->e+y*160,v->temp+y*160,22);
            int x=35+8*(j?31-k:k);
            boite(v,x,y+1,4,19,10);
            point(v,x+1,y+10,1);
        }
        return;
    }
    W *etat=(W *)(v->e+65044L);
    if(*etat!=0x6801)copie(v->e,v->temp,200);
    else copie(v->e+etat[1],v->temp+etat[1],etat[2]);
    *etat=0x6801;
    int t=v->t,a=t/3,ecart=6+((127-onde(v,t/3+64))*19>>7);
    int l=99+osc(v,t/4,18),x=160+osc(v,t/6,30);
    // Mémoriser les lignes touchées sur cette page, broches et témoins compris.
    int haut=borne(98-ecart-32,0,36),bas=borne(98+ecart+38,160,200);
    etat[1]=haut*160;
    etat[2]=bas-haut;
    feuille(v,98+ecart,a,l,8);
    feuille(v,98,a,l,4);
    if(ecart>20){
        boite(v,x-17,92,34,11,10);
        boite(v,x-13,94,26,7,3);
        boite(v,x-9,96,18,3,11);
    }
    feuille(v,98-ecart,a,l,6);
    // Le boîtier laisse apparaître le silicium puis se referme.
    int u=(t/4)&15;
    for(int j=0;j<2;j++){
        int y=j?156:39;
        int fin=j?15-u:u;
        boite(v,66+12*fin,y-3,8,7,11);
    }
    point(v,x,98-ecart,2);
}
static void lecteur(Vue *v){
    int t=v->t;
    prepare(v,F_DISQUE);
    W *etat=(W *)(v->e+65044L);
    // Après insertion, seules la roue et la tête de lecture se déplacent.
    if(*etat!=0x6802 || t<320)copie(v->e,v->temp,200);
    else{
        disque(v->e+24*160+24,v->temp+24*160+24,156);
        tete(v->e+84*160+96,v->temp+84*160+96,64);
    }
    *etat=t<320?0:0x6802;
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

    if(t>396)for(int i=0;i<22;i++){
        int px=x+(i*5+t%5);
        boite(v,px,119+osc(v,t*2-i*6,14),4,((i+t/6)&1)?13:5,10+i%5);
    }
}
// Couples de pointeurs longs alignés sur un mot, lus par transferts.i.
typedef struct {const void *source; void *dest;} Transfert;
static void plans(Vue *v){
    Transfert *liste=(Transfert *)(v->temp+32004);
    int t=v->t;
    // Déploiement, quatre solos, houle puis réunion sur la photo originale.
    // Les stores se rouvrent en sens opposés à la dernière phrase.
    int large=borne((t-72)/3,0,42)-borne((t-940)/4,0,42);
    int houle=borne((t-758)/5,0,14)-borne((t-1080)/4,0,14);
    int stores=borne((t-1190)/2,0,48)-borne((t-1370)/2,0,48);
    for(int j=0;j<4;j++){
        int phase=t/2+j*64;
        int dx=osc(v,phase,large),dy=osc(v,phase+64,large/2);
        for(int i=0;i<25;i++){
            int u=8*i+dy;
            if(u<0)u+=200;
            if(u>=200)u-=200;
            int k=dx+osc(v,i*10+j*64-t,houle)+(i&1?stores:-stores);
            k=borne(k,-64,64);
            liste->source=v->a->bandes[j][(k>>2)&3][u]+4-(k>>4);
            liste->dest=v->e+i*1280+2*j;
            liste++;
        }
    }
}
static void champ(Vue *v,int zoom){
    U *p=v->temp;
    int t=v->t;
    if(zoom){
        matrice(p,v->a->cuivre[0][0],v->a->rotation[t]);
    }else{
        // Deux fronts dérivent en sens opposés. Les décalages de ligne
        // déplacent les centres du plasma et font onduler la diagonale.
        U *x=p+2000,*diago=x+80;
        W *lignes=(W *)(diago+336);
        int a=osc(v,t/3,52),b=osc(v,t/5+64,60);
        int pente=osc(v,t/3,112);
        int pas=4+osc(v,t/5,3);
        for(int i=0;i<80;i++)
            x[i]=(onde(v,i*pas+t+a)+onde(v,i*7-t/2+b))>>1;
        for(int i=0;i<336;i++)diago[i]=onde(v,i*(8-pas)+t/2)>>1;
        for(int i=0;i<50;i++){
            int y=((i-25)*pente>>6)+osc(v,i*4+t,9);
            lignes[2*i]=(y-t/3+b)&255;
            lignes[2*i+1]=(onde(v,i*6+t+b)+onde(v,i*3-t+a))>>1;
        }
        ondes(p,x,diago,lignes);
    }
    agrandit(v->e,p,v->a->paires);
}
// Deux pages alternées, chacune contient deux phases. Une empreinte
// permanente par image, quel que soit le nombre de billes déjà présentes.
typedef void (*CopieBille)(void *,void *,int);
static void bobs(Vue *v,CopieBille transfert,int pas){
    int phase=pas&3;
    U *e=v->e+(phase>>1)*32256L;
    W *etat=(W *)(v->e+65024L)+(phase>>1)*4;
    U *sauve=v->temp+phase*768;
    if(etat[0]!=0x424f){
        initialise(e,0);
        etat[0]=0x424f;
        etat[1]=0;
    }
    // Seules les trois billes de tête sont mobiles par-dessus le ruban.
    // Rendre leur fond en sens inverse, sans effacer les billes permanentes.
    if(etat[1]){
        for(int j=2;j>=0;j--){
            const W *p=v->a->positions[etat[1]-1+j*6];
            transfert(e+p[0],sauve+j*256,1);
        }
        etat[1]=0;
    }
    if(pas<1408){
        const W *p=v->a->positions[pas];
        boule(e+p[0],v->a->bille[(pas/4)%6][p[1]]);
        for(int j=0;j<3;j++){
            int avance=pas+6+j*6;
            p=v->a->positions[avance];
            transfert(e+p[0],sauve+j*256,0);
            boule(e+p[0],v->a->bille[(pas/4+2+j)%6][p[1]]);
        }
        etat[1]=pas+7;
    }else{
        // Nettoyage en deux volets depuis les bords, sur les 32 derniers pas
        // de chaque phase. La boucle suivante repart sur quatre images vides.
        int k=(pas-1408)/4;
        int y=k*100/32,h=(k+1)*100/32-y;
        bande(e,0,320,y,y+h,0);
        bande(e,0,320,200-y-h,200-y,0);
    }
}
extern void verre(U *,const U *,const W *,int);
static void loupe(Vue *v){
    int t=v->t;
    U *e=v->e;
    W *etat=(W *)(v->temp+33000L);
    if(*etat!=0x4c50){
        initialise(v->temp,0);
        for(int i=0;i<226;i++){
            const W *p=v->a->positions[i*4];
            boule(v->temp+p[0],v->a->bille[i%6][p[1]]);
        }
        *etat=0x4c50;
    }
    copie(e,v->temp,200);
    int cx=(160+osc(v,t/3,102))&~1,cy=100+osc(v,t/2,56);
    verre(e+(cy-40)*160,v->temp+cy*160,v->a->loupe[0],cx);
    for(int i=0;i<48;i++){
        int a=(i*256)/48;
        boite(v,cx+osc(v,a,40),cy+osc(v,a+64,40),3,3,i<19?12:15);
    }
    point(v,cx+28,cy-28,2);
    if(t>430){
        int l=borne(t-430,0,100);
        boite(v,60,100-l,200,2*l,1);
        if(l>20)texte(v,"YM2149",91,85,4,4,14);
    }
}
static void caoutchouc(Vue *v){
    int t=borne(v->t,0,767),a=t/6;
    int lev=v->t>=768?(v->t-768)*2:0;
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
    prepare(v,F_PIANO);
    copie(v->e,v->temp,200);
    // Chaque note n'a qu'un seul marteau, même en cas d'unisson.
    for(int j=0;j<3;j++){
        int c=j==0?4:j==1?10:13;
        for(int i=14;i>=0;i--){
            if(k+i>=256)continue;
            int n=v->a->touches[k+i][j];
            if(!n)continue;
            int x=4+n*12,y=133-8*i+(t%6)*8/6;
            if(i){
                boite(v,x+2,y,7,6,c);
                if(i==1||n!=v->a->touches[k+i-1][j])boite(v,x+2,y+5,7,1,15);
            }else{
                int h=6-t%6;
                boite(v,x+2,126+h,7,10,c);
                boite(v,x+3,145,5,39,c);
                boite(v,x,180,11,6,c);
                boite(v,x,180,11,1,15);
                if(h>=4)point(v,x+5,140,1);
            }
        }
    }
    if(t>1344)for(int n=0;n<24;n++){
        int h=borne((t-1344)*2-absint(n-12)*10,0,200);
        if(h)boite(v,16+n*12,0,12,h,n%2?5:6);
    }
}
static void pantin(Vue *v,int t,int d,int ombre){
    int saut=borne(42-absint(t%384-288),0,42);
    int x=125+osc(v,t/2,57)+d,y=106+osc(v,t*2,4)-d/2-saut/2;
    ((W *)(v->e+65044L))[1+ombre]=((x-40)>>4)*8;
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
    if(!ombre){
        boite(v,x-6,y-49,19,10,1);
        boite(v,x+2,y-46,3,4,13);boite(v,x+9,y-46,3,4,13);
        boite(v,x-8,y-18,19,15,7);
        for(int k=0;k<3;k++)boite(v,x-6+k*5,y-15,3,8,k==(t/12)%3?11:8);
        boite(v,x-10,y+5,24,2,10);
    }
    int a=osc(v,t/2,17)-saut/2;
    ligne(v,x,y-14,x-22,y-6,7,c);
    ligne(v,x-22,y-6,x-33,y-20+a,6,c);
    ligne(v,x+9,y-19,x+27,y-25+a/2,8,c);
    ligne(v,x+27,y-25+a/2,x+45,y-41+a,7,or);
    boite(v,x+43,y-46+a,10,10,c);
    boite(v,x+26,y-25+a/2,6,6,haut);
    if((!ombre && v->t<1080)||(ombre && v->t>=1080)){
        int h=ombre?0:8+absint(osc(v,t/4,22));
        point(v,x+47,y-41+a-h,ombre?3:2);
    }
}
static void theatre(Vue *v){
    prepare(v,F_SCENE);
    W *etat=(W *)(v->e+65044L);
    // Les deux silhouettes occupent chacune moins de 112 pixels après alignement.
    if(*etat!=0x6803)copie(v->e,v->temp,200);
    else for(int i=1;i<=2;i++)acteur(v->e+etat[i],v->temp+etat[i],168);
    *etat=v->t>1300?0:0x6803;
    int avance=borne((v->t-720)/6,0,44);
    pantin(v,v->t+12+avance,31+avance/2,1);
    pantin(v,borne(v->t,0,1110),0,0);
    if(v->t>1300){
        int l=borne((v->t-1300)*3/4,0,160);
        boite(v,0,0,l,168,7);boite(v,320-l,0,l,168,7);
        for(int i=5;i<l;i+=12){
            boite(v,i,0,3,168,8);boite(v,317-i,0,3,168,8);
        }
    }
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
    U *r=v->temp+19000;
    reflets(r,p+16*112+16,v->a->reflet+900);
    agrandit(v->e,r,v->a->paires);
}
static void espace(Vue *v){
    int t=v->t;
    int cx=160+osc(v,t/4,69),cy=100+osc(v,t/3,25);
    if(t<256){
        int avance=borne(t-48,0,208);
        for(int i=0;i<5;i++){
            int x=borne(24+i*64+osc(v,i*51+t,avance/4),0,303);
            int y=borne(92+osc(v,i*51+t/2,avance/2),0,184);
            boule(v->e+y*160+(x>>4)*8,v->a->bille[i][x&15]);
        }
    }
    unsigned h=125;
    for(int i=1;i<190;i++){
        h=h*25173u+13849u;
        int z=16+((i*83-t)&255);
        int dx=(int)(h>>8)-128,dy=(h&255)-128;
        int x=cx+dx*115/z,y=cy+dy*82/z;
        if((unsigned)x>=320||(unsigned)y>=200)continue;
        int r=z<50?3:z<108?2:1;
        boite(v,x,y,r,r,11+r);
        if(z<48)ligne(v,x,y,x+dx/5,y+dy/6,1,15);
    }
    if(t>408)for(int i=0;i<4;i++)point(v,(i&1)?309:10,(i&2)?190:9,3);
}
extern void bandeau(U *,const void *);
extern void torsion(U *,const void *,int);
extern void pivot(U *,const void *,const W *);
extern void envers(U *,const void *,const W *);
extern void houle(U *,const void *,const W *);
// Chaque page garde son témoin d’initialisation et sa dernière date.
extern void vaguelette(U *,const W *);
static void titre(Vue *v,W *pose,int pas,int credits){
    int t=v->t;
    if(pose[0]!=1+credits || t<=pose[1]){
        initialise(v->e,0);
        initialise(v->e+9280,0);
        for(int i=0;i<2;i++){
            int y=i?190:66;
            boite(v,0,y,320,1,i?9:5);
            boite(v,0,y+1,320,1,i?10:13);
        }
        // Les segments éteints occupent les plans fixes. Le premier
        // plan écrit par Montage.i illumine seulement les segments actifs.
        static const W grille[]={0x0f3c,0xf3cf,0x3cf3,0xcf3c,0xf3cf,0x3cf0};
        for(int canal=0;canal<3;canal++)for(int x=0;x<6;x++){
            W *m=(W *)(v->e+160+56*canal+8*x);
            m[1]=grille[x];
            m[240+(canal==1?3:2)]=grille[x];
            m[320+(canal==1?3:2)]=grille[x];
        }
    }
    torsion(v->e,v->a->vis,pas);
    torsion(v->e+31040,v->a->vis,-pas);
    if(credits){
        for(int i=0;i<20;i++){
            int y=91+osc(v,t*2+i*5,14);
            vaguelette(v->e+y*160+i*8,v->a->generique[t&3][(t>>2)+i]);
        }
        pose[0]=2;
        pose[1]=t;
        return;
    }
    bandeau(v->e+40000L,v->a->defile[t&7][(t>>3)%48]);
    int p=-1;
    if(t<60)p=144+borne(t-12,0,47);
    else if(t>=352 && t<544)p=t-352;
    else if(t>=1488)p=t-1488;
    const W *centre=v->a->titre[3][9];
    U *e=v->e+11680;
    if(p<0)houle(e,centre,v->a->houle+t);
    else if(p<96)pivot(e,centre,v->a->pivot[p]);
    else envers(e,centre,v->a->pivot[p-96]+112);
    pose[0]=1;
    pose[1]=t;
}
static const int dates[]={DATES};
static const W palettes[][16]={
 {0x001,0x011,0x012,0x034,0x176,0x112,0x223,0x345,0x421,0x632,0x752,0x775,0x345,0x467,0x677,0x777},
 {0x000,0x011,0x012,0x014,0x126,0x246,0x212,0x422,0x620,0x741,0x753,0x776,0x333,0x444,0x655,0x766},
 {0x001,0x103,0x215,0x327,0x557,0x102,0x213,0x334,0x514,0x733,0x753,0x776,0x437,0x657,0x677,0x777},
 {0x001,0x113,0x215,0x336,0x467,0x577,0x677,0x777,0x776,0x764,0x753,0x742,0x623,0x414,0x213,0x102},
 {0x001,0x012,0x023,0x034,0x156,0x111,0x322,0x543,0x521,0x731,0x753,0x775,0x345,0x467,0x677,0x777},
 {0x001,0x477,0x213,0x777,0x125,0x247,0x422,0x514,0x612,0x731,0x753,0x776,0x357,0x477,0x677,0x777},
 {0x001,0x102,0x113,0x224,0x235,0x357,0x324,0x715,0x623,0x742,0x764,0x776,0x047,0x277,0x557,0x777}};
__attribute__((section(".entree")))
int scene(U *e,int t,const Art *a,U *temp,W *pal,CopieBille transfert,int pasBilles){
    int s=0;while(s<FIN-1&&t>=dates[s+1])s++;
    Vue vue={e,a,temp,t-dates[s]},*v=&vue;
    int couleur=(s==VITRE||s==RETOUR||s==CALQUES)?1:s==RAM?6:s==PLASMA?3:s==OMBRE?4:0;
    int niveau=borne((v->t<dates[s+1]-t?v->t:dates[s+1]-t)/4,0,7);
    if(s==BORDS||s==VAGUE){
        // Préparer les trois pages pendant le noir initial. En fondu,
        // le fond uni ne demande que l'ouverture des bords haut et bas.
        if(v->t<28)niveau=borne((v->t-12)/2,0,7);
        // Les couleurs fixes restent en place, le timer B anime le métal.
        if(niveau!=7 || !pal[250] || !pal[17]){
            for(int i=0;i<16;i++){
                int c=palettes[5][i];
                if(niveau<7)c=((c>>8)*niveau/7<<8)|(((c>>4)&7)*niveau/7<<4)|((c&7)*niveau/7);
                pal[i]=c;
            }
        }
        pal[17]=niveau==7;
        *(W *)(temp+33000L)=0;
        W *phases=(W *)(e+65024L);
        phases[0]=phases[4]=0;
        titre(v,pal+250,pasBilles,s==VAGUE);
        return s;
    }
    for(int i=0;i<16;i++){
        int c=palettes[couleur][s==PLASMA?(i+t/3)&15:i];
        // Un reflet court le long du chapelet sans récrire de pixels.
        if((s==BOBS || s==LOUPE) && i>=1 && i<=6){
            static const W eclats[]={0x742,0x765,0x777,0x377,0x157,0x325};
            c=eclats[(i-1+6-((s==BOBS?pasBilles:v->t)/4)%6)%6];
        }
        if(s==RAM && (i==13||i==10||i==7)){
            if(v->t>1260+i*11)c=0x113;
            else if((v->t/6+i)%32<2)c=0x777;
        }
        if(s==CALQUES){
            // Faire ressortir chaque poids binaire à tour de rôle. Les trois
            // autres restent en filigrane. Retour progressif aux teintes de la pièce.
            static const W teintes[]={0x157,0x275,0x735,0x762};
            int p=v->t-128;
            if(p>=0 && p<576){
                int j=p/144,u=p%144;
                int a=borne((u<72?u:144-u)/4,0,7);
                int cible=i&(1<<j)?teintes[j]:i?0x112:0;
                int melange=0;
                for(int k=0;k<12;k+=4)
                    melange|=((((c>>k)&7)*(7-a)+((cible>>k)&7)*a+3)/7)<<k;
                c=melange;
            }
        }
        if(niveau<7)c=((c>>8)*niveau/7<<8)|(((c>>4)&7)*niveau/7<<4)|((c&7)*niveau/7);
        pal[i]=c;
    }
    if(s!=CPU && s!=FDC && s!=OMBRE)*(W *)(e+65044L)=0;
    if(s!=BOBS){
        W *phases=(W *)(e+65024L);
        phases[0]=phases[4]=0;
    }
    if(s!=LOUPE&&s!=FDC&&s!=RAM&&s!=CPU&&s!=MIDI&&s!=OMBRE)*(W *)(temp+33000L)=0;
    if(s!=MIDI&&s!=RAM&&s!=CPU&&s!=CALQUES&&s!=CARTE&&s!=FDC&&s!=OMBRE&&s!=PLASMA&&s!=ZOOM&&s!=ETAIN&&s!=BOBS&&s!=LOUPE)
        initialise(e,0);
    // Le mot 250 précède les compteurs des billes au mot 256.
    pal[250]=0;
    if(s!=RAM)pal[251]=0;
    pal[17]=0;
    switch(s){

    case VITRE:case RETOUR:piece(v,s==RETOUR);break;
    case RAM:ville(v,pal+251);break;
    case CPU:puce(v);break;
    case FDC:lecteur(v);break;
    case CALQUES:plans(v);break;
    case PLASMA:case ZOOM:champ(v,s==ZOOM);break;
    case BOBS:bobs(v,transfert,pasBilles);break;
    case LOUPE:loupe(v);break;
    case YM:caoutchouc(v);break;
    case MIDI:piano(v);break;
    case OMBRE:theatre(v);break;
    case ETAIN:metal(v);break;
    case CIEL:espace(v);break;
    }
    return s;
}
