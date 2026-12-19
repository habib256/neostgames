// Projection sur 68000, coordonnées du plan C103088 en quarts de pixel.
// Le plan X est horizontal. Deux sommets d'une même rangée partagent le diviseur.
typedef struct { short x,y,d,s,c; } Camera;
typedef struct { short y,k; } Rangee;
typedef struct { unsigned char *e; Camera v; int t; } Monde;
extern void remplit(void *,int,int,int,int,int,int,int);

static inline int divise(long n,int d){
    __asm__("divs.w %1,%0":"+d"(n):"d"(d):"cc");
    return (int)n;
}
static inline long produit(int a,int b){return (long)a*b;}
static inline Rangee proj(Monde *m,int y,int z){
    Camera *v=&m->v;
    int dy=y-v->y;
    int profondeur=v->d-((produit(dy,v->c)+produit(z,v->s))>>8);
    if(profondeur<48)profondeur=48;
    int k=divise(200L*1024,profondeur);
    int h=(produit(dy,v->s)-produit(z,v->c))>>8;
    return (Rangee){100+(int)((produit(k,h)+512)>>10),k};
}
static inline int abscisse(Monde *m,Rangee r,int x){
    return 160+(int)((produit(x-m->v.x,r.k)+512)>>10);
}
static inline void face(Monde *m,int y,int b,int x,int r,int u,int v,int col){
    if(y>=b || y>=200 || b<=0 || (x>=320 && u>=320) || (r<=0 && v<=0))return;
    if(x>=r && u>=v)return;
    remplit(m->e,y,b,x,r,u,v,col);
}
extern void bande(void *,int,int,int,int,int);
static inline void rect(Monde *m,int x,int r,int y,int b,int col){
    bande(m->e,x,r,y,b,col);
}
static void plat(Monde *m,int x,int r,Rangee a,Rangee b,int col){
    face(m,a.y,b.y,abscisse(m,a,x),abscisse(m,a,r),abscisse(m,b,x),abscisse(m,b,r),col);
}
// Un pavé vu du haut et de face. La paroi latérale est partagée en trois
// trapèzes aux ordonnées des sommets intermédiaires.
static int entre(int x,int r,int y,int b,int h){
    if(b==y)return x;
    return x+divise(produit(r-x,h-y),b-y);
}
static void flanc(Monde *m,Rangee a,Rangee b,Rangee c,Rangee d,int x,int col){
    int i=abscisse(m,a,x),j=abscisse(m,b,x),k=abscisse(m,c,x),l=abscisse(m,d,x);
    if((i<0 && j<0 && k<0 && l<0)||(i>=320 && j>=320 && k>=320 && l>=320))return;
    if(b.y>c.y){Rangee tmp=b;b=c;c=tmp;int t=j;j=k;k=t;}
    int p=entre(i,k,a.y,c.y,b.y),q=entre(j,l,b.y,d.y,c.y);
    if(p<j || (p==j && k<q)){
        face(m,a.y,b.y,i,i,p,j,col);
        face(m,b.y,c.y,p,j,k,q,col);
        face(m,c.y,d.y,k,q,l,l,col);
    }else{
        face(m,a.y,b.y,i,i,j,p,col);
        face(m,b.y,c.y,j,p,q,k,col);
        face(m,c.y,d.y,q,k,l,l,col);
    }
}
static void boite(Monde *m,int x,int r,int y,int b,int z,int col,int devant){
    Rangee a=proj(m,y,z),d=proj(m,b,0);
    if(a.y>=200||d.y<=0)return;
    Rangee h=proj(m,b,z),c=proj(m,y,0);
    if(x>m->v.x && z>=24 && h.y-a.y>7)flanc(m,a,h,c,d,x,1);
    if(r<m->v.x && z>=24 && h.y-a.y>7)flanc(m,a,h,c,d,r,1);
    plat(m,x,r,a,h,col);
    plat(m,x,r,h,d,devant);
}
typedef struct {short x,y,w,h,z;} Puce;
static const Puce puces[]={
    {268,30,31,22,14},{390,30,34,22,14},{431,30,56,22,14},{494,30,68,22,14},{567,30,68,22,14},
    {56,50,18,22,15},{56,79,18,22,15},{462,84,43,18,6},{525,84,61,18,6},
    {415,77,9,54,9},{72,125,14,61,13},{451,120,61,18,6},{549,146,73,18,6},
    {283,147,175,2,6},{283,149,2,85,6},{456,149,2,85,6},{290,184,61,18,6},
    {565,183,37,18,5},{565,218,37,18,5},{283,234,175,2,6},
    {165,239,48,48,7},{94,249,43,18,6},{256,254,29,9,4},{303,254,29,9,4},
    {382,273,48,48,7},{256,280,29,9,4},{303,280,29,9,4},{94,324,43,18,6}
};
// Une rangée de contacts d'un pixel en vue lointaine. Seuls les deux
// plans de poids fort sont posés sur le bord des boîtiers.
extern void picots(void *,long,int,int);
static inline void contacts(Monde *m,Rangee a,int x,int r,int pas){
    if((unsigned)a.y>=200)return;
    picots(m->e+a.y*160,produit(a.k,x-m->v.x)+164352L,a.k*pas,(r-x-1)/pas);
}
// Les pistes se rejoignent en biais avant le blindage et les supports.
extern void piste(void *,int,long,long);
static void faisceau(Monde *m,int x,int y,int dx,int dy,int pas,int n){
    Rangee a=proj(m,y,0),b=proj(m,y+dy,0);
    if(a.y>=200 || b.y<=0 || b.y<=a.y)return;
    for(int i=0;i<n;i++,x+=pas){
        int u=abscisse(m,a,x),v=abscisse(m,b,x+dx);
        if((u<0 && v<0) || (u>=320 && v>=320))continue;
        int h=b.y-a.y;
        int pente=divise(produit(v-u,256),h);
        int y=a.y<0?0:a.y,bas=b.y>200?200:b.y;
        long pos=(long)u*65536+32768+produit(y-a.y,pente)*256;
        piste(m->e+160*y,bas-y-1,pos,(long)pente*256);
    }
}
extern void memoires(void *,int,long,long,int);
extern void initialise(void *,long);
// Tester la largeur visible au bord supérieur plutôt qu’au fond du décor.
static int couvre(Monde *m,Rangee nord,Rangee sud){
    if(nord.y>0 || sud.y<200)return 0;
    int gauche=abscisse(m,nord,324),droite=abscisse(m,nord,2160);
    if(gauche<=0 && droite>=320)return 1;
    int haut=entre(gauche,abscisse(m,sud,324),nord.y,sud.y,0);
    int fin=entre(droite,abscisse(m,sud,2160),nord.y,sud.y,0);
    return haut<=-2 && fin>=322;
}
static void fond(Monde *m){
    static const short contour[][4]={{56,636,35,115},{81,636,115,197},{56,636,197,257},{56,540,257,360}};
    // Si les quatre coins sont dans la surface, effacer en vert directement.
    Rangee nord=proj(m,140,0),sud=proj(m,1440,0);
    int plein=couvre(m,nord,sud);
    initialise(m->e,plein?65535L:0L);
    if(!plein)for(int i=0;i<4;i++){
        const short *p=contour[i];
        plat(m,p[0]*4,p[1]*4,proj(m,p[2]*4,0),proj(m,p[3]*4,0),2);
    }
    if(m->v.d>400){
        if(m->v.d>760){
            faisceau(m,1080,180,-70,365,38,3);
            faisceau(m,1900,660,-180,334,44,3);
            faisceau(m,1430,272,210,270,48,3);
        }
        faisceau(m,496,768,92,198,52,3);
        faisceau(m,1330,963,150,276,48,3);
        if(m->v.d>820)faisceau(m,1630,1230,140,110,48,3);
        faisceau(m,740,740,-64,192,48,3);
    }
    int proche=m->v.y>1300 && m->v.d<260 && m->v.x>820 && m->v.x<1060;
    // Pistes parallèles et coudes du circuit. La paire dorée guide la caméra.
    if(!proche)for(int i=0;i<12;i+=2){
        int y=293*4+i*6;
        Rangee a=proj(m,y,0),b=proj(m,y+3,0);
        if(b.y>a.y)plat(m,640+i*6,1510-i*6,a,b,i%3?3:4);
    }
    for(int i=0;i<6;i++){
        int y=1386+i*10;
        Rangee a=proj(m,y,0),b=proj(m,y+4,0);
        if(a.y==b.y)b.y++;
        plat(m,592+i*12,1400-i*12,a,b,(i==1 || i==3)?10:3);
    }
    if(proche)return;
    // Boîtiers mémoire sur quatre colonnes. Même projection pour toute la rangée.
    if(m->v.y<1000 || m->v.d>=480)for(int j=7;j>=0;j--){
        int y=264+64*j;
        Rangee b=proj(m,y+36,16);
        if(b.y<0)break;
        if(b.y>=200)continue;
        int h=produit((36*b.k)>>4,m->v.s)>>14;
        if(h<1)h=1;
        long depart=produit(544-m->v.x,b.k)+164352L;
        long pas=produit(132,b.k);
        int largeur=(b.k+8)>>4;
        if(b.y>=h && largeur<=16){
            memoires(m->e+b.y*160,h-1,depart,pas,largeur);
            continue;
        }
        for(int i=0;i<4;i++,depart+=pas){
            int x=depart>>10;
            if(x+largeur<=0 || x>=320)continue;
            rect(m,x,x+largeur,b.y-h,b.y,5);
            picots(m->e+b.y*160,depart,24*b.k,2);
        }
    }
    // Rejeter en bloc les premiers composants si même le blindage est au-dessus du champ.
    unsigned premier=proj(m,944,0).y<=0?20:0;
    for(unsigned i=premier;i<sizeof puces/sizeof *puces;i++){
        const Puce *p=puces+i;
        int x=p->x*4,y=p->y*4,r=x+p->w*4,b=y+p->h*4,z=p->z*4;
        Rangee bas=proj(m,b,0);
        if(bas.y<=0)continue;
        int gauche=abscisse(m,bas,x),droite=abscisse(m,bas,r);
        if(gauche>340||droite< -20)continue;
        int metal=i<5||(i>=13 && i<=15)||i==19;
        if(droite-gauche<=80){
            // Au loin, bord du boîtier commun aux deux faces.
            Rangee haut=proj(m,y,z);
            int h=(produit((produit(z,bas.k)>>4),m->v.c)+8192)>>14;
            rect(m,gauche,droite,haut.y,bas.y-h,metal?13:6);
            if(h)rect(m,gauche,droite,bas.y-h,bas.y,metal?12:1);
            if(p->h==48){
                int marge=(droite-gauche)>>3;
                rect(m,gauche+marge,droite-marge,haut.y+marge,bas.y-h-marge,5);
                int y=(haut.y+bas.y)>>1;
                rect(m,gauche+2*marge,droite-2*marge,y,y+1,12);
            }
            if(!metal && p->w>=16)contacts(m,bas,x+4,r,20);
            continue;
        }
        boite(m,x,r,y,b,z,metal?13:6,metal?12:1);
        if(!metal)contacts(m,proj(m,b,z),x+4,r,12);
        if(p->h==48){
            boite(m,x+18,r-18,y+18,b-18,z+5,5,7);
            plat(m,x+40,r-40,proj(m,y+80,z+5),proj(m,y+94,z+5),12);
        }else if(!metal && p->w>15){
            plat(m,x+12,r-12,proj(m,y+12,z),proj(m,y+18,z),7);
        }
    }
}
extern void patte(void *,int,int,int,int);
extern void grave(void *,int,int,long,int);
static void processeur(Monde *m){
    boite(m,752,1140,1264,1372,32,5,6);
    Rangee haut=proj(m,1264,32),bas=proj(m,1372,32);
    if(bas.y<=0||haut.y>=200)return;
    rect(m,abscisse(m,bas,752),abscisse(m,bas,1140),bas.y-1,bas.y,7);
    if(bas.y-haut.y<23){
        plat(m,792,1030,proj(m,1300,32),proj(m,1310,32),12);
    }else{
        // Les limites des traits sont projetées ensemble, une ligne de lettres à la fois.
        Rangee b=proj(m,1292,32);
        for(int j=0;j<7;j++){
            Rangee a=b;
            b=proj(m,1299+j*7,32);
            int y=a.y<0?0:a.y,fin=b.y>200?200:b.y;
            if(y>=fin)continue;
            int k=(a.k+b.k)>>1;
            long ligne=produit(802-m->v.x,k)+164352L;
            grave(m->e+160*y,fin-y-1,j,ligne,k*7);
        }
    }
    // Une patte en équerre par contact, avec son reflet mobile et sa pastille.
    Rangee a=proj(m,1372,20),b=proj(m,1379,20),c=proj(m,1379,0);
    Rangee e=proj(m,1375,0),f=proj(m,1383,0);
    if(c.y-a.y<=7){contacts(m,b,755,1140,12);return;}
    int reflet=m->t%96/3;
    long depart=produit(755-m->v.x,b.k)+164352L;
    int pas=12*b.k;
    for(int i=0;i<32;i++,depart+=pas){
        if(depart>=327680L)break;
        int l=depart>>10,r=(depart+(pas>>1))>>10;
        if(r<=0)continue;
        int x=755+i*12;
        if(c.y-b.y<8){
            rect(m,l,r,a.y,c.y,i==reflet?15:13);
            continue;
        }
        int u=abscisse(m,c,x),v=abscisse(m,c,x+6);
        int largeur=(v-u+1)>>1;
        if(f.y-e.y>=3)rect(m,u-largeur,v+largeur,e.y,f.y,9);
        if(c.y-b.y>22){
            if(u==l)rect(m,l,r,b.y,c.y,i==reflet?15:12);
            else if(i!=reflet && b.y>=0 && c.y<=200 && r-l<=16)
                patte(m->e+b.y*160,l,r-l,u,c.y-b.y);
            else face(m,b.y,c.y,l,r,u,v,i==reflet?15:12);
            int p=abscisse(m,a,x);
            if(p>=l-1 && p<=l+1)rect(m,l,r,a.y,b.y,i==reflet?11:14);
            else face(m,a.y,b.y,p,p+r-l,l,r,i==reflet?11:14);
        }else{
            rect(m,l,r,b.y,c.y,i==reflet?15:12);
            rect(m,l,r,a.y,b.y,i==reflet?11:14);
        }
    }
}
static void impulsion(Monde *m){
    int u=m->t;
    int x;
    if(u<192)x=752+u/3;
    else if(u<576)x=816+((u-192)*2)/3;
    else x=1072+(u-576)/3;
    Rangee a=proj(m,1398,3);
    int p=abscisse(m,a,x),r=1+(a.k>>9);
    int y=a.y;
    if(r>9)r=9;
    rect(m,p-r*3,p+r*3,y,y+1,11);
    rect(m,p-2*r,p+2*r,y-r/2,y+r/2+1,10);
    rect(m,p-r,p+r+1,y-r,y+r+1,11);
    rect(m,p,p+1,y-2*r,y+2*r+1,15);
    rect(m,p-r/2,p+r/2+1,y-r/2,y+r/2+1,15);
}
// Seize points de conduite, aucune image ni liste de sommets projetés.
static const Camera trajet[]={
    {1384,780,1720,247,66},{1280,874,1520,239,92},{1080,1040,1120,222,128},
    {850,1200,670,201,158},{715,1280,410,181,181},{729,1320,310,167,194},
    {788,1350,204,147,210},{840,1362,146,128,222},{906,1368,116,112,230},
    {970,1368,116,112,230},{1036,1364,132,128,222},{1100,1350,182,147,210},
    {1170,1320,309,167,194},{1260,1210,595,201,158},{1340,1040,1040,222,128},
    {1380,870,1500,239,92}};
static int interp(int a,int b,int t){return a+((produit(b-a,t)+128)>>8);}
#ifdef SUITE
// Trois mouvements complémentaires. Le premier passage reste celui de l'essai.
static const Camera suite[49]={
    {1384,780,1720,247,66},{1300,650,1520,250,52},{1160,580,1280,245,73},
    {998,540,1050,239,92},{872,510,835,222,128},{760,490,700,211,144},
    {697,470,610,201,158},{695,435,551,201,158},{750,421,521,201,158},
    {823,443,554,211,144},{963,473,606,222,128},{1170,521,721,222,128},
    {1394,576,886,239,92},{1637,601,1002,245,73},{1864,586,1018,247,66},
    {2011,535,970,239,92},{2110,480,862,222,128},{2160,423,708,211,144},
    {2200,412,616,201,158},{2208,427,561,201,158},{2193,465,557,211,144},
    {2131,503,600,222,128},{2045,571,681,230,110},{1943,651,790,245,73},
    {1831,738,902,247,66},{1726,824,989,245,73},{1620,896,1024,239,92},
    {1510,945,1024,230,110},{1410,968,990,222,128},{1320,962,925,211,144},
    {1250,945,881,201,158},{1180,918,830,201,158},{1112,893,752,201,158},
    {1039,861,718,211,144},{975,816,685,222,128},{910,761,660,239,92},
    {850,688,620,245,73},{800,611,601,247,66},{756,554,581,247,66},
    {734,526,560,245,73},{738,501,521,239,92},{760,478,480,230,110},
    {781,455,437,222,128},{799,434,390,211,144},{811,416,350,201,158},
    {818,400,310,190,171},{820,387,268,181,181},{822,375,227,167,194},
    {822,364,198,147,210}};
#endif
__attribute__((section(".entree")))
void dessin(unsigned char *e,int t,int delta){
    int i=t/48,u=(t%48)*256/48;
    const Camera *a=trajet+i,*b=trajet+((i+1)&15);
#ifdef SUITE
    if(i>=16){a=suite+(i-16);b=a+1;}
#endif
    Monde m={e,{interp(a->x,b->x,u)+delta,interp(a->y,b->y,u),interp(a->d,b->d,u),
                interp(a->s,b->s,u),interp(a->c,b->c,u)},t};
    fond(&m);
    processeur(&m);
    impulsion(&m);
}
