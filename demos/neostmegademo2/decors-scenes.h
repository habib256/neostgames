// Décors décodés dans le même tampon de 32 000 octets à tour de rôle.
// Le dictionnaire est réinitialisé entre tableaux.
static W images[NB_FONDS][200][80];
static void ecritFonds(void){
    W offsets[NB_FONDS];
    W flux[32768];
    int fin=0;
    for(int f=0;f<NB_FONDS;f++){
        W *src=&images[f][0][0];
        int tete[65536],prec[16000],litteral=-1;
        memset(tete,-1,sizeof tete);
        offsets[f]=mot(fin);
        for(int i=0;i<16000;){
            int n=0,dist=0;
            for(int j=tete[src[i]],lim=64;j>=0 && lim--;j=prec[j]){
                int k=1;
                while(i+k<16000 && src[i+k]==src[j+k])k++;
                if(k>n){n=k;dist=i-j;}
                if(k>=128)break;
            }
            assert(fin+2<32768);
            if(n>=3){
                flux[fin++]=mot(-n);
                flux[fin++]=mot(dist);
                litteral=-1;
            }else{
                if(litteral<0)litteral=fin++;
                flux[fin++]=src[i];
                flux[litteral]=mot(fin-litteral-1);
                n=1;
            }
            while(n--){prec[i]=tete[src[i]];tete[src[i]]=i;i++;}
        }
        fprintf(stderr,"Backdrop %d: %d bytes cumulative\n",f,fin*2);
    }
    assert(fwrite(offsets,sizeof offsets,1,stdout)==1);
    assert(fwrite(flux,2,fin,stdout)==(size_t)fin);
}
static void pixel(int f,int x,int y,int c){
    if((unsigned)x>=320 || (unsigned)y>=200)return;
    W *p=images[f][y]+(x>>4)*4;
    W bit=mot(32768>>(x&15));
    for(int i=0;i<4;i++)p[i]=(p[i]&~bit)|((c>>i&1)?bit:0);
}
static void rect(int f,int x,int y,int l,int h,int c){
    for(int j=0;j<h;j++)for(int i=0;i<l;i++)pixel(f,x+i,y+j,c);
}
static void inscrit(int f,const char *s,int x,int y,int l,int h,int c){
    for(;*s;s++,x+=6*l)for(int j=0;j<7;j++)for(int i=0;i<5;i++)
        if(d.lettres[*s-32][j]&(16>>i))rect(f,x+i*l,y+j*h,l,h,c);
}
static void coulisses(void){
    // Scène à l'italienne, rampe de lampes et trois rangs de spectateurs.
    for(int y=0;y<200;y++)for(int x=0;x<320;x++){
        double r=hypot((x-156)*.84,y-99);
        int c=r<56?11:r<80?10:r<106?9:8;
        if(y>162)c=y==163?10:y<168?8:5;
        int u=x<160?x:319-x;
        if(u<22+abs(y-93)/5 || y<13+12*cos((x%64-32)*.075)){
            int a=(int)(3+2.99*cos(.34*u+.003*y));
            const int rideau[]={1,5,6,7,8,9};
            c=rideau[a];
            if(y>85 && y<93)c=y<88?11:10;
        }
        pixel(F_SCENE,x,y,c);
    }
    for(int x=7;x<320;x+=17){
        rect(F_SCENE,x,171,8,2,9);rect(F_SCENE,x+2,170,4,2,11);
        int y=184+(x*7%8);
        for(int j=-7;j<8;j++){
            int r=sqrt(49-j*j);
            rect(F_SCENE,x-r,y+j,2*r+1,1,0);
        }
        rect(F_SCENE,x-8,y+5,18,14,0);
    }
}
static void mecanique(void){
    for(int y=0;y<200;y++){
        rect(F_PIANO,0,y,320,1,y<140?1:y<144?8:5);
        if(y%24==0 && y<140)rect(F_PIANO,12,y,294,1,2);
    }
    for(int n=0;n<24;n++){
        int x=16+n*12;
        rect(F_PIANO,x,19,1,115,n%4?2:4);
        rect(F_PIANO,x+2,127,7,11,6);
        rect(F_PIANO,x+3,126,5,3,10);
        rect(F_PIANO,x,146,11,44,12);
        rect(F_PIANO,x,146,10,40,14);
        rect(F_PIANO,x,146,2,40,15);
        rect(F_PIANO,x,188,11,2,7);
    }
    for(int n=0;n<23;n++)if(n%7!=2 && n%7!=6){
        int x=24+n*12;
        rect(F_PIANO,x,145,7,27,0);rect(F_PIANO,x+1,145,4,23,6);
        rect(F_PIANO,x+1,167,4,1,12);
    }
    for(int x=4;x<320;x+=304)for(int y=20;y<140;y+=10)
        rect(F_PIANO,x,y,6,5,10);
    for(int j=0;j<2;j++){
        int y=j?192:2;
        for(int k=0;k<6;k++)rect(F_PIANO,0,y+k,320,1,(int[]){6,8,10,11,9,7}[k]);
    }
    inscrit(F_PIANO,"MIDI",142,10,2,1,11);
    rect(F_PIANO,12,140,296,2,11);
}
static void circuits(void){
    for(int y=0;y<200;y++){
        int w=abs(y-100);
        rect(F_CPU,0,y,320,1,w>77?2:w>50?1:0);
        if(w>44 && ((w*w/47)%12==0))rect(F_CPU,0,y,320,1,3);
        for(int i=-12;i<=12;i++)if(w>44)
            pixel(F_CPU,160+i*(w-31)/2,y,4);
    }
    for(int j=0;j<2;j++)for(int n=0;n<8;n++){
        int x=j?319:0,y=40+n*16,l=6+(n*11)%25;
        rect(F_CPU,x-(j?l:0),y,l+1,1,4);
        rect(F_CPU,x+(j?-l:l)-2,y-2,5,5,5);
        rect(F_CPU,x+(j?-l:l)-1,y-1,3,3,10);
    }
    for(int n=0;n<16;n++)for(int j=0;j<2;j++)
        rect(F_CPU,66+n*12,j?155:38,8,2,n%4?4:10);
    rect(F_CPU,111,5,98,21,0);
    rect(F_CPU,108,181,103,12,0);
    inscrit(F_CPU,"MC68000",120,8,2,2,15);
    inscrit(F_CPU,"16 BIT   8 MHZ",119,184,1,1,13);
}
static void panorama(void){
    // Soleil strié et bureaux. Le bas de l'image est réservé au viaduc.
    int f=F_VILLE;
    for(int y=0;y<200;y++)rect(f,0,y,320,1,y<18?0:y<37?1:y<51?2:y<63?3:6);
    for(int i=0;i<110;i++)pixel(f,(i*73+17)%320,(i*i*13+3*i)%59,i%3?4:14);
    for(int y=-38;y<=38;y++){
        int r=sqrt(38*38-y*y);
        if(y<0||y%5>0)rect(f,211-r,49+y,2*r+1,1,y< -24?11:y< -9?10:y<11?9:8);
    }
    for(int i=0;i<42;i++){
        int x=i*8,h=60+(i*19+i*i*7)%23;
        rect(f,x,h,8,90,3);rect(f,x+1,h-4,5,4,3);
        rect(f,x+2,h+2,1,16,6);
    }
    for(int i=0;i<15;i++){
        int x=22*i,y=39+(i*37+i*i*7)%49;
        if(i>=8 && i<=10)y=83;
        rect(f,x,y,20,127-y,1);rect(f,x+3,y-5,10,5,1);
        rect(f,x,y,18,1,12);rect(f,x+16,y+1,3,118-y,4);
        rect(f,x+4,y-15,1,11,5);rect(f,x+4,y-16,1,1,11);
        for(int k=0;k<15;k++)for(int j=0;j<3;j++)
            if((i*7+j*3+k*13)%5 && y+k*5<111)
                rect(f,x+2+4*j,y+3+k*5,2,2,(k+i)%4?3:5);
    }
    for(int i=0;i<8;i++){
        int x=40*i,y=78+(i*13)%22;
        rect(f,x,y,38,122-y,0);rect(f,x+1,y+1,36,1,i%2?7:13);
        rect(f,x+3,y+4,32,12,2);
        for(int k=0;k<8;k++)rect(f,x+4+4*k,y+6,3,8,(i+k)%3?4:8);
        if(i==1||i==5)inscrit(f,i==1?"RAM":"BANK",x+7,y+6,1,1,15);
        for(int j=0;j<6;j++)rect(f,x+4+5*j,y+18,2,9,5);
    }
    // Trois bandes périodiques de 24, 24 et 16 lignes.
    rect(f,0,120,320,80,0);
    for(int i=0;i<8;i++){
        int x=40*i;
        rect(f,x,120,39,23,1);rect(f,x+2,122,35,18,2);
        rect(f,x+2,122,35,1,7);rect(f,x+2,139,35,1,12);
        if(i%3==0)inscrit(f,i?"BANK":"RAM",x+7,127,1,1,13);
        else for(int j=0;j<6;j++)rect(f,x+4+j*5,126,3,10,(i+j)%3?4:10);
        rect(f,x,144,40,1,13);rect(f,x,146,40,19,4);
        rect(f,x,147,40,1,15);rect(f,x,162,40,2,7);
        rect(f,x+1,149,10,13,1);rect(f,x+3,150,6,6,12);
        rect(f,x+13,149,25,9,2);
        for(int j=0;j<4;j++)rect(f,x+14+j*6,150,5,6,j==i%4?11:13);
        rect(f,x+3,165,33,2,3);
        rect(f,x,168,40,1,12);rect(f,x,171,40,2,8);
        rect(f,x+4,173,3,11,5);rect(f,x+8,174,21,2,3);
        for(int j=0;j<10;j++)rect(f,x+9+j*2,177,1,4,4);
    }
    for(int j=0;j<5;j++)rect(f,0,184+3*j,320,1,j<2?3:1);
    for(int i=0;i<18;i++)rect(f,i*19,186,3,12,2);
}

static void boitier(void){
    int f=F_BOITIER;
    for(int n=0;n<32;n++)for(int j=0;j<2;j++){
        int x=35+n*8;
        int y=j?130:41;
        rect(f,x,j?152:10,2,38,3);
        rect(f,x-1,j?186:8,5,5,4);
        rect(f,x,y,5,22,12);rect(f,x+1,y,2,21,15);
        rect(f,x+3,y,1,20,13);
    }
    rect(f,21,63,278,67,5);
    rect(f,23,65,274,61,7);
    rect(f,24,66,270,57,6);
    rect(f,26,68,266,52,1);
    rect(f,27,69,264,50,2);
    rect(f,32,74,7,7,0);rect(f,33,75,5,4,5);
    rect(f,21,88,7,18,0);rect(f,28,92,3,10,0);
    inscrit(f,"MC68000",79,77,4,4,0);
    inscrit(f,"MC68000",78,76,4,4,15);
    inscrit(f,"MOTOROLA    8 MHZ",108,110,1,1,13);
    for(int i=0;i<8;i++)rect(f,253+i*4,78,2,28,5);
}
