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
// Tracés continus et chanfreins pour le lettrage gravé. Le II est
// solidaire du sous-titre, y compris pendant l'ouverture et la sortie.
static int encre(int x,int y){
    y-=6;
    int petit=y>=76;
    if(petit){
        y-=76;
        if(y<0 || y>=28)return 0;
        x-=46+(27-y)/5;
        if(x>=200 && x<226)return (x-200)%16<10;
        if(x<0 || x>=192 || x%24>=20)return 0;
    }else{
        if(y<0 || y>=63)return 0;
        x-=20+(62-y)/4;
        if(x<0 || x>=270 || x%54>=45)return 0;
    }
    int w=petit?4:9,u=x%(w*6),v=7*w-1-y,r=5*w-1-u;
    int bord=u<w || r<w,barre=y<w || v<w,milieu=abs(y-7*w/2)<=w/2;
    int angle=(u<r?u:r)+(y<v?y:v);
    char c=petit?"MEGADEMO"[x/24]:"NEOST"[x/54];
    switch(c){
    case 'N': return bord || abs(u-w/2-y*4/7)<=w/2;
    case 'E': return u<w || barre || (milieu && r>=w);
    case 'O': return angle>=w && (bord || barre);
    case 'S': return angle>=w && (barre || milieu || (y<7*w/2?u<w:r<w));
    case 'T': return y<w || (u>=w*2 && u<3*w);
    case 'M': return bord || (y<4*w && abs((u<r?u:r)-w/2-y/2)<=w/2);
    case 'G': return angle>=w && (u<w || barre || (milieu && u>=2*w) || (r<w && y>=3*w));
    case 'A': return (u<r?u:r)+y>=w && (bord || y<w || milieu);
    case 'D': return r+(y<v?y:v)>=w && (bord || barre);
    }
    return 0;
}
static void gravure(void){
    for(int y=0;y<112;y++)for(int x=16;x<304;x++){
        int petit=y>=78,b=petit?1:2;
        int c=encre(x-2,y-2)||encre(x-4,y-4)?2:0;
        if(encre(x,y)){
            c=1;
            if(!encre(x+b,y+b))c=2;
            if(!encre(x-b,y-b) || (petit && x>=246))c=3;
        }
        if(!c)continue;
        for(int phase=0;phase<7;phase++){
            int u=x+phase-3;
            assert(u>=16 && u<304);
            for(int i=0;i<2;i++)if(c>>i&1)
                d.titre[phase][9+y][2*(u/16-1)+i]|=mot(32768>>(u&15));
        }
    }
}
// Une phase par trame, 8 phases par mot de 16 pixels. La fenêtre
// inclut l'ancienne silhouette de la même page, trois trames plus tôt.
static void torsades(void){
    static const int tons[2][8]={{2,2,4,5,12,13,14,15},{2,6,7,8,9,10,11,15}};
    for(int p=0;p<128;p++){
        // Enveloppe commune aux deux sens de rotation sur trois VBL.
        int haut=64,bas=0;
        for(int j=-6;j<=21;j++)for(int face=0;face<4;face++){
            double a=(p+j*.5)*M_PI/64;
            int y=ceil(32+6*sin(a)+15.5*sin(a+face*M_PI/2));
            if(y<haut)haut=y;
            if(y>bas)bas=y;
        }
        assert(bas-haut<=33);
        d.vis[p][0]=mot(haut*160);
        for(int x=0;x<16;x++){
            double a=(p+x*.5)*M_PI/64;
            double centre=32+6*sin(a);
            for(int face=0;face<4;face++){
                double b=a+face*M_PI/2;
                double y0=centre+15.5*sin(b),y1=centre+15.5*cos(b);
                if(y1<=y0)continue;
                for(int y=ceil(y0);y<y1;y++){
                    assert(y>=haut && y<haut+33);
                    double u=(y-y0)/(y1-y0);
                    double spec=pow(fabs(cos(b+.55)),24);
                    int k=1+(int)(3*(y1-y0)/23+2*spec+1.6*(1-u));
                    if(k>6)k=6;
                    int bande=(int)(u*32);
                    if(bande<=1)k=7;
                    else if(bande>=30)k=1;
                    else if(bande==4||bande==26)k=2;
                    else if(bande==5||bande==27)k=6;
                    else if(bande>=11 && bande<21){
                        // Le maillon voyage avec sa face, y compris au
                        // passage d'un groupe de seize pixels au suivant.
                        int uvis=(x+2*p)&15;
                        k=(uvis>=2 && uvis<14)?1:4;
                        if(uvis>=4 && uvis<12 && bande>=13 && bande<=17)k=6;
                    }
                    point(d.vis[p]+1+4*(y-haut),x,tons[face&1][k]);
                }
            }
        }
    }
    // Après un demi-tour, la projection se lit en sens inverse.
    for(int p=0;p<96;p++)for(int j=0;j<112;j++){
        double a=p*M_PI/96,y=j-55.5,den=cos(a)-y*sin(a)/215;
        int v=112;
        if(fabs(den)>.01 && fabs(y/den)<56)v=(int)(56+y/den);
        d.pivot[p][j]=mot(72*v);
    }
    // Une fenêtre de 112 mots glisse dans un seul profil. Un mot
    // combine le décalage horizontal (banque) et vertical (ligne).
    for(int i=0;i<1600;i++){
        int dx=0,dy=0;
        int debut=i<544?171:655,fin=i<544?352:1488;
        if(i>debut && i<fin){
            double rampe=fmin(1,fmin(i-debut,fin-i)/44.);
            double amplitude=.5-.5*cos(M_PI*rampe);
            double a=2*M_PI*(i-debut)/154.;
            double onde=exp(-pow((i-1040.)/157.,2));
            dx=lround(amplitude*3*sin(a+.7*sin(.55*a)));
            dy=lround(amplitude*((2+6*onde)*sin(a*1.35+.3)+onde*sin(a*2.7)));
        }
        int pas=72*(dx*130+dy);
        assert(abs(pas)<32768 && abs(dy)<=9);
        d.houle[i]=mot(pas);
    }
}
// Une paire de couleurs par interruption. Le fond traverse les marges,
// le reflet suit les pixels d'indice 1 du métal, à la cadence vidéo.
static void prismes(void){
    static const W tons[3][8]={
        {0x001,0x013,0x025,0x047,0x167,0x377,0x577,0x777},
        {0x001,0x102,0x302,0x512,0x731,0x752,0x775,0x777},
        {0x001,0x103,0x214,0x425,0x636,0x747,0x767,0x777}};
    static const W chrome[]={0x247,0x357,0x467,0x577,0x677,0x777,0x764,0x742,0x624,0x436,0x225,0x236};
    FILE *f=fopen("out/prismes","wb");assert(f);
    for(int p=0;p<128;p++)for(int y=0;y<110;y++){
        double a=p*2*M_PI/128;
        W fond=0x001;
        for(int i=0;i<3;i++){
            double b=a+i*2*M_PI/3;
            double r=fabs(y-54-45*sin(b));
            int k=7-(int)(r/(1.1+.35*cos(b)));
            if(k>0){
                // Atténuer progressivement le ruban en passant derrière
                // le titre et garder l'éclat des deux bandes au croisement.
                double bord=fmin(y,109-y);
                double force=1-.52*fmin(1,fmax(0,(bord-16)/15.));
                int c=tons[i][(int)ceil(k*force)];
                for(int bit=0;bit<=8;bit+=4){
                    int masque=7<<bit;
                    if((c&masque)>(fond&masque))fond=(fond&~masque)|(c&masque);
                }
            }
        }
        int j=(int)(y+9*sin(a)+5*cos(2*a)+36)%36;
        static const W or[]={0x513,0x721,0x742,0x753,0x776,0x777,0x765,0x753,0x742,0x721,0x613,0x412};
        W paire[]={mot(fond),mot(y==109?0x577:(y>=70?or:chrome)[j/3])};
        assert(fwrite(paire,sizeof paire,1,f)==1);
    }
    fclose(f);
}
// 128 caractères de six pixels. Les vingt colonnes de garde
// permettent une lecture continue même à cheval sur le bouclage.
static void defile(void){
    static const char message[129]=
        "     BREAKING BORDERS   /   NEOST MEGADEMO II   /   68000 AT 8 MHZ"
        "   /   50 HZ   /   3 YM VOICES   /   GREETINGS TO THE ST SCENE";
    for(int p=0;p<8;p++)for(int x=0;x<68*16;x++){
        int u=(x+2*p)%768;
        int c=message[u/6];
        if(!c || c==' ' || u%6==5)continue;
        for(int y=0;y<7;y++){
            int ligne=c=='/'?1<<(y*4/6):d.lettres[c-32][y];
            if(ligne&(16>>(u%6)))d.defile[p][x/16][y]|=mot(32768>>(x&15));
        }
    }
    // 64 caractères de 48 pixels à quatre pixels par VBL.
    static const char credits[]="       CODE ART MUSIC   VERHILLE ARNAUD    THANKS ST SCENE      ";
    assert(sizeof credits==65);
    for(int p=0;p<4;p++)for(int x=0;x<212*16;x++){
        int u=x+4*p;
        if(u>=3072 || u%48>=40 || u%8==7)continue;
        int c=credits[u/48]-32;
        for(int y=0;y<7;y++)if(d.lettres[c][y]&(16>>(u/8%6)))
            d.generique[p][x/16][y]|=mot(32768>>(x&15));
    }
    // Quinze segments de six pixels pour les registres de volume.
    FILE *f=fopen("out/niveaux","wb");assert(f);
    for(int niveau=0;niveau<16;niveau++){
        W masque[6]={0};
        for(int x=0;x<6*niveau;x++)if(x%6<4)
            masque[(x+4)/16]|=mot(32768>>((x+4)&15));
        assert(fwrite(masque,sizeof masque,1,f)==1);
    }
    fclose(f);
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
            for(int rang=0;rang<6;rang++){
                W *m=d.bille[rang][p][y][t/16];
                m[4]|=mot(32768>>(t&15));
                point(m,t&15,c==8||c==9?1+rang:c);
            }
        }
    }
}
#include "decors-scenes.h"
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
        point(images[F_DISQUE][y],x,c);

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
        // Un circuit distinct au centre de la tuile. Le zoom révèle
        // le marquage puis repart vers les pistes et les vias.
        if(x>=17 && x<=46 && y>=19 && y<=44){
            c=1;
            if(x==17||x==46||y==19||y==44)c=4;
            if(x>=17 && x<46 && y>=28 && y<35){
                int dx=x-17;
                if(dx%6<5 && (d.lettres["68000"[dx/6]-32][y-28]&(16>>(dx%6))))c=15;
            }
        }
        if(x>=19&&x<46 && (x%3==1) && ((y>=15&&y<20)||(y>=44&&y<49)))c=13;
        // Un octet entier pour x évite un décalage par point sur 68000.
        for(int u=x;u<256;u+=64){
            d.cuivre[0][y][u]=c<<4;
            d.cuivre[1][y][u]=c;
        }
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
    // Une suite de positions espacées d'une VBL. La courbe se déforme
    // progressivement et repasse devant les boucles déjà déposées.
    for(int i=0;i<1536;i++){
        double a=i*2*M_PI/1024;
        int x=lround(150+104*sin(3*a)+33*sin(7*a+.6));
        int y=lround(92+61*sin(4*a)+27*sin(8.5*a));
        assert(x>=0 && x<304 && y>=0 && y<=184);
        d.positions[i][0]=mot(y*160+(x>>4)*8);
        d.positions[i][1]=mot(x&15);
    }
    // Rotation accélérée, freinage puis inversion autour du via.
    for(int i=0;i<1536;i++){
        double phase=i*2*M_PI/1536;
        double angle=8*sin(phase)+.55*sin(phase*3);
        double rayon=exp(.92*sin(phase*4-.8)+.22*sin(phase*9));
        int dx=lround(256*rayon*cos(angle)),dy=lround(256*rayon*sin(angle));
        double derive=(1+cos(phase))*.5;
        int u=lround(256*(31+derive*19*sin(phase*3)));
        int v=lround(256*(31+derive*14*cos(phase*2)));
        d.rotation[i][0]=mot(u-40*dx+25*dy);
        d.rotation[i][1]=mot(v-40*dy-25*dx);
        d.rotation[i][2]=mot(dx);
        d.rotation[i][3]=mot(dy);
    }
    defile();
    gravure();
    torsades();
    prismes();
    relief();
    fonds();
    // Quatre mots de marge de chaque côté, pour les translations de ±64 px.
    for(int j=0;j<4;j++)for(int phase=0;phase<4;phase++)
        for(int y=0;y<207;y++)for(int x=0;x<320;x++){
            int u=x+phase*4;
            if(d.decors[y%200][4*(x>>4)+j]&mot(32768>>(x&15)))
                d.bandes[j][phase][y][4+(u>>4)]|=mot(32768>>(u&15));
        }
    FILE *f=fopen("out/clavier","rb");assert(f);
    assert(fread(d.touches,1,768,f)==768 && fread(d.voix,1,768,f)==768);
    fclose(f);
    coulisses();mecanique();circuits();panorama();boitier();
    assert(fwrite(&d,1,sizeof d-sizeof d.index,stdout)==sizeof d-sizeof d.index);
    ecritFonds();
    return ferror(stdout);
}
