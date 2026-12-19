// « Sous tension ». Les deux phrases se répondent sur ré mineur, si bémol,
// sol mineur et la suspendu. Un pas de séquenceur dure six interruptions.
#include <stdio.h>
#include <math.h>
static void note(int n,double glisse){
    int p=lround(125000/(440*exp2((n-69+glisse)/12.)));
    putchar(p&255); putchar(p>>8);
}
int main(void){
    // 0 prolonge la note, -1 laisse respirer le thème.
    static const int chant[8][16]={
        {69,0,0,72,0,74,0,0,0,0,-1,69,0,65,0,0},
        {0,0,-1,62,0,65,0,69,0,0,67,0,65,0,-1,0},
        {62,0,0,0,0,60,62,0,65,0,0,0,-1,62,0,0},
        {64,0,0,0,0,0,-1,0,61,0,64,0,67,0,69,0},
        {77,0,0,76,0,74,0,0,72,0,-1,69,0,72,74,0},
        {0,0,0,0,-1,69,0,70,0,0,69,0,65,0,0,0},
        {67,0,0,0,70,0,69,0,0,0,65,0,62,0,0,-1},
        {64,0,0,0,0,0,0,-1,61,0,0,64,0,67,0,-1}};
    static const int base[]={38,34,31,33,38,34,31,33};
    static const int harmonie[][4]={{50,57,65,64},{46,53,62,69},{43,50,58,65},{45,52,61,67}};
    static const int arp[]={0,1,2,1,3,2,1,2,0,1,2,3,2,1,3,1};
    static const int rythme[]={0,-1,-1,12,-1,-1,0,-1,7,-1,12,-1,0,-1,7,-1};
    int hauteur=69,age=0,grave=38,decay=0;
    for(int t=0;t<768;t++,age++,decay++){
        int m=t/96,k=t/6%16,i=t%6;
        if(!i && chant[m][k]){hauteur=chant[m][k];age=0;}
        if(!i && rythme[k]>=0){grave=base[m]+rythme[k];decay=0;}
        int grosse=(k==0||k==6||k==10)&&i<4;
        int caisse=(k==4||k==12)&&i<5;
        int charley=(k%4==2|| (m>=4&&k%4==3))&&i<2;
        note(grave,grosse?22-6*i:0);
        note(harmonie[m%4][arp[k]],0);
        note(hauteur<0?69:hauteur,age<8?0:.18*sin(age*.68));
        putchar(caisse?13:charley?2:6);
        putchar(caisse||charley?0x2a:0x38);
        putchar(grosse?15:decay>12?0:12-decay/3);
        putchar(caisse?14-i:charley?10-i*2:9-i/2);
        putchar(hauteur<0?0:age<2?13:age<10?12:age<19?11:age<30?9:7);
    }
    return ferror(stdout);
}
