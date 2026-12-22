// « De l'autre côté ». Séquenceur de studio, pas de six VBL.
// Les quatre dictionnaires sont lus dans le même ordre par le lecteur 68000.
#include <stdio.h>
#include <math.h>
#include <assert.h>
#include <string.h>
#include "spectacle.h"
static U banque[32768],clavier[2][256][3];
static int taille,positions[4][2000],nombre[4];
static int code(int voie,U *p,int n){
    for(int i=0;i<nombre[voie];i++){
        int pos=positions[voie][i];
        if(!memcmp(banque+pos,p,n))return pos;
    }
    assert(nombre[voie]<2000 && taille+n<=32768);
    int pos=taille;
    memcpy(banque+pos,p,n);
    positions[voie][nombre[voie]++]=pos;taille+=n;
    return pos;
}
static void hauteur(U *p,int note,double detune){
    int v=lround(125000/(440*exp2((note-69+detune)/12.)));
    p[0]=v;p[1]=v>>8;
}
static const int montage[]={DATES};
static const int original[]={0,1536,4608,6144,7680,9216,10752,12288,13824,15360,16896,18480,20016,21552,23088,24624,26160,28464,30000};
// Les quatre familles de phrases se répondent par groupes de quatre mesures.
// 0 tient la note, -1 la coupe, 1..6 désignent les degrés de l'accord.
static int phrase(int scene,int mes,int k){
    static const int famille[]={0,1,2,3,2,0,1,3,2,1,3,1,0,2,0,3,1,0};
    static const int motifs[][16]={
        {1,0,2,0,-1,0,3,0,0,0,0,0,5,0,2,0},
        {4,0,0,0,0,0,3,0,0,0,2,0,0,0,-1,0},
        {3,0,4,0,-1,6,0,0,4,0,3,0,2,0,5,0},
        {1,0,0,2,3,0,0,4,0,0,-1,0,3,2,5,0},
        {1,0,-1,3,0,2,0,-1,1,0,3,0,4,0,-1,3},
        {4,0,3,0,2,0,-1,1,0,0,5,2,3,0,0,0},
        {1,2,3,0,4,0,3,0,-1,2,3,0,6,0,4,0},
        {3,0,-1,1,2,0,3,0,4,0,6,4,3,0,2,0},
        {4,0,0,0,3,0,2,0,1,0,0,0,-1,0,5,0}
    };
    if(mes%8==7)return motifs[8][k];
    return motifs[2*famille[scene]+((mes/2+mes/8)%2)][k];
}

int main(int argc,char **argv){
    // Néon conserve ses dictionnaires d'origine, y compris les décalages.
    int neon=argc==2 && !strcmp(argv[1],"--neon");
    // Fondamentales en ré mineur, si bémol, fa et dominante.
    static const int basses[][8]={{38,34,41,36,38,34,31,33},{38,38,36,34,31,34,33,33},
        {41,36,38,34,41,40,38,36},{31,38,34,36,31,34,33,33}};
    static const int theme[][16]={
        {1,0,0,2,0,4,0,0,0,-1,1,0,2,0,0,-1},
        {4,0,3,0,2,0,1,0,0,0,-1,0,2,0,3,0},
        {1,0,0,-1,0,2,3,4,0,0,0,-1,3,0,2,0},
        {2,0,1,0,0,0,4,0,0,3,0,2,0,1,0,-1},
        {4,0,0,0,0,0,0,0,0,0,0,0,2,0,0,0},
        {1,0,2,0,3,0,2,0,4,0,3,0,2,0,1,0}};
    static const int arp[][8]={{0,1,2,1,3,2,1,2},{0,2,1,3,2,1,3,1},{3,2,1,0,2,1,0,1}};
    static const int ton[]={0,0,5,0,-2,3,0,5,7,3,0,5,0,-2,5,0,0,0};
    int s=0,age=0,mel=69,grave=38,tenue=0;
    const int *dates=neon?original:montage;
    for(int t=0;t<dates[FIN];t+=6){
        if(t==dates[s+1])s++;
        int u=t-dates[s],mes=u/96,k=u/6%16;
        int repos=s==VITRE||s==RETOUR||s==CALQUES||s==OMBRE;
        int base=basses[(s+mes/8)%4][mes%8],fond=base+ton[s];
        int accord[]={0,base==38||base==31||base==40?3:4,7,12,2,14};
        int lead=theme[repos&&mes%2==0?4:(mes+s+mes/8)%6][k];
        if(!neon)lead=phrase(s,mes,k);
        if(lead){mel=lead<0?0:fond+24+accord[lead-1];age=0;}
        if(k==0||k==6||k==10||k==14||(!repos&&k==3)){
            grave=fond+(k==3?12:k==14?7:0);tenue=0;
        }
        int haut=fond+12+accord[arp[(s+mes/4)%3][k%8]]+(k%4==2?12:0);
        int kick=!repos&&(k==0||k==6||k==10);
        int caisse=!repos&&(k==4||k==12);
        int charley=!repos&&(k%4==2 || (mes%4==3&&k%2));
        if(!neon){
            // La basse rebondit à l’octave. Les arpèges laissent
            // respirer la mélodie quand le dessin ralentit.
            if(k==14 && !repos && mes%2)grave=fond+12;
            if(repos)haut=fond+12+accord[arp[s%3][k/2]];
            if(!repos && mes%4==3){
                kick=k==0||k==6||k==9;
                caisse=k==4||k==12||k==15;
                charley=k==2||k==7||k==10||k==14;
                if(k==9){grave=fond;tenue=0;}
            }
        }
        int intro=s==VITRE?mes/4:3;
        if(s==MIDI){
            int notes[]={grave,haut,mel};
            for(int j=0;j<3;j++)clavier[0][u/6][j]=notes[j]?1+notes[j]%24:0;
        }
        U blocs[4][36]={{0}};
        for(int i=0;i<6;i++){
            int tic=i<4&&kick,bruit=(caisse&&i<5)||(charley&&i<2);
            hauteur(blocs[0]+2*i,grave,tic?20-6*i:0);
            hauteur(blocs[1]+2*i,haut,0);
            hauteur(blocs[2]+2*i,mel?mel:69,age>9?.18*sin((age%12)*M_PI/6):0);
            U *p=blocs[3]+6*i;
            p[0]=caisse?13:2;p[1]=bruit?0x2a:0x38;
            p[2]=tic?15:tenue>=18?0:12-tenue/4;
            p[3]=bruit?(caisse?14-i:10-2*i):repos?(k%2?0:9-i/2):9-i/2;
            p[4]=mel?(age<2?13:age<12?12:age<24?10:8):0;
            if(!neon){
                if(tic)hauteur(blocs[0]+2*i,grave,18-6*i);
                if(caisse)p[0]=14-2*i;
                p[2]=tic?15-i/2:tenue>=18?0:(repos?10:12)-tenue/3;
                p[3]=bruit?(caisse?14-2*i:10-3*i):
                     repos?(k%2?0:9-i):((k%4==0?10:8)-i);
                p[4]=mel?(age<2?13:age<8?12:age<16?11:age<24?10:8):0;
                if(mel && age<2 && !repos && s!=MIDI)
                    hauteur(blocs[2]+2*i,mel,age?0.12:0.38);
            }
            if(intro<1)p[2]=0;
            if(intro<2)p[3]=0;
            if(intro<3)p[4]=0;
            if(s==VITRE&&mes<4&&k==0&&i<3){p[1]=0x2a;p[3]=12-i*3;}
            if(s==YM){
                if(mes<6)for(int j=0;j<3;j++)if(j!=mes/2)p[2+j]=0;
                if(mes>=15){p[2]=p[3]=p[4]=0;if(mes==16&&k%4==0){p[1]=0x2a;p[3]=14-2*i;}}
                if(u<1536 && !i)memcpy(clavier[1][u/6],p+2,3);
            }
            if(s==RETOUR && u>dates[FIN]-dates[RETOUR]-384)for(int j=2;j<=4;j++)p[j]=p[j]*(dates[FIN]-t)/384;
            age++;tenue++;
        }
        for(int j=0;j<4;j++){int pos=code(j,blocs[j],j==3?36:12);putchar(pos>>8);putchar(pos&255);}
    }
    FILE *f=fopen(neon?"out/neon.notes":"out/notes","wb");assert(f);fwrite(banque,1,taille,f);fclose(f);
    if(neon)return 0;
    f=fopen("out/clavier","wb");assert(f);fwrite(clavier,1,sizeof clavier,f);fclose(f);
    fprintf(stderr,"YM dictionary: %d bytes\n",taille);
}
