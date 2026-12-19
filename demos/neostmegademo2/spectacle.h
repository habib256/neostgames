// Les structures communes au générateur et au ST ne contiennent que
// des octets ou des mots de 16 bits stockés en ordre Motorola.
typedef unsigned char U;
typedef unsigned short W;
typedef signed char S;
typedef struct {
    S sin[256];
    U lettres[64][7], cuivre[64*64],reflet[1801];
    U alignement;
    W goutte[32*32],loupe[40*40][2];
    W paires[2][256][4], decors[200][80], logo[80][80];
    W bille[16][16][3][5];
    W disque[200][80],ombre[200][80];
    U touches[256][3],voix[256][3];
} Art;
enum { VITRE,CARTE,RAM,CPU,FDC,CALQUES,PLASMA,ZOOM,BOBS,LOUPE,YM,MIDI,OMBRE,ETAIN,CIEL,BORDS,VAGUE,RETOUR,FIN };
#define DATES 0,1536,4608,6144,7680,9216,10752,12288,13824,15360,16896,18480,20016,21552,23088,24624,26160,28464,30000
