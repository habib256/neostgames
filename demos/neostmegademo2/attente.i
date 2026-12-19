; Laisser au TOS ses interruptions pendant les lectures. Réutiliser
; l'écran physique de démarrage, sans réserver une page dans la BSS.
AfficheCourse
    move.w #2,-(sp)
    trap #14
    addq.l #2,sp
    move.l d0,Ecran
    lea DessinCourse+32,a0
    move.l d0,a1
    move.l #FinCourse-DessinCourse-32,d0
    bsr Decompacte
    pea PaletteCourse(pc)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    move.l Ecran,a0
    lea 179*160+40(a0),a0
    move.l a0,Jauge
    rts
PaletteCourse
    lea $ffff8240.w,a0
    lea SauvePalette,a1
    lea DessinCourse,a2
    moveq #7,d0
.copie
    move.l (a0),(a1)+
    move.l (a2)+,(a0)+
    dbra d0,.copie
    move.l $70.w,VblTos
    move.l #FileCourse,$70.w
    rts
; Traits de vitesse de part et d'autre du personnage. Le TOS garde
; le rythme du lecteur et du clavier, même pendant le Fread bloquant.
FileCourse
    movem.l d0-d1/a0,-(sp)
    move.l Ecran,a0
    move.w $468.w,d0
    and.w #15,d0
    move.w #$001f,d1
    rol.w d0,d1
    move.w d1,39*160+10(a0)
    move.w d1,99*160+146(a0)
    rol.w #6,d1
    move.w d1,44*160+12(a0)
    move.w d1,104*160+148(a0)
    add.w d0,d0
    rol.w d0,d1
    move.w d1,120*160+10(a0)
    move.w d1,57*160+146(a0)
    movem.l (sp)+,d0-d1/a0
    move.l VblTos,-(sp)
    rts
VblTos dc.l 0
; Huit cases pour les lectures, une pour LZ4, une pour la prédiction.
Progression
    move.l Jauge,a0
    addq.l #8,Jauge
    moveq #7,d0
.ligne
    move.l #$00007ffe,(a0)
    move.l #$7ffe0000,4(a0)
    lea 160(a0),a0
    dbra d0,.ligne
    rts
; Arrêter les traits de vitesse juste avant le lancement. Conserver
; l'image et ses couleurs tant que la scène prépare ses propres pages.
ArreteCourse
    move.l VblTos,$70.w
    rts
MasqueCourse
    pea RestaurePalette(pc)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    clr.l Jauge
    move.l Ecran,a0
    moveq #0,d0
    move.w #7999,d1
.noir
    move.l d0,(a0)+
    dbra d1,.noir
    rts
RestaurePalette
    move.l VblTos,$70.w
    lea $ffff8240.w,a0
    lea SauvePalette,a1
    moveq #7,d0
.copie
    move.l (a1)+,(a0)+
    dbra d0,.copie
    rts
DessinCourse incbin "out/course.bin"
FinCourse
    even
