// Les structures communes au générateur et au ST ne contiennent que
// des octets ou des mots de 16 bits stockés en ordre Motorola.
typedef unsigned char U;
typedef unsigned short W;
typedef signed char S;
enum { F_DISQUE,F_SCENE,F_PIANO,F_CPU,F_VILLE,F_BOITIER,NB_FONDS };
typedef struct {
    S sin[256];
    U lettres[64][7], reflet[1801];
    U alignement;
    W goutte[32*32],loupe[40*40][2];
    W paires[2][256][4], decors[200][80], logo[80][80];
    W bille[6][16][16][2][5];
    W positions[1536][2];
    U touches[256][3],voix[256][3];
    U cuivre[2][64][256];
    W rotation[1536][4];
    // Sept décalages horizontaux entourés de neuf lignes de garde.
    W titre[7][130][36],vis[128][1+33*4],pivot[96][112],houle[1600];
    W defile[8][68][7];
    // 4 plans, 4 phases de 4 pixels, 7 lignes pour le bouclage vertical.
    W bandes[4][4][207][28];
    W generique[4][212][7];
    W index[NB_FONDS],flux[];
} Art;
enum { VITRE,CARTE,RAM,CPU,FDC,CALQUES,PLASMA,ZOOM,BOBS,LOUPE,YM,MIDI,OMBRE,ETAIN,CIEL,BORDS,VAGUE,RETOUR,FIN };
#define DATES 0,1536,4608,6144,7680,8448,9984,11520,13056,14592,15168,15984,17520,19056,20592,21168,22704,23472,24240
