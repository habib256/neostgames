require_relative 'ngfixture'
require_relative 'probe'

Dir.mktmpdir do |w|
  File.binwrite("#{w}/grid.png",indexed_png(fixture.l*2))
  system(NGTOOL,'anim',"#{w}/grid.png",'--frame','32x13','--pivot','7,8',
         '--format','sparse','-o',"#{w}/bank.nga",exception:true)
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_ANIM equ 1
    NG_TRACES equ 1
    NG_TRACE_MAX equ 2
    #{'NG_TRACE_UNROLL equ 1' if ENV['UNROLL']=='1'}
        section text
        include "include/asm/neost.i"
    Trace macro
        move.w #\\1,d0
        move.w #\\2,d1
        move.w #\\3,d2
        move.w #\\4,d3
        bsr NgTrace
        endm
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        move.w #119,d7
    Attend
        stop #\$2300
        dbra d7,Attend
        move.w #\$2700,sr
        lea Banque,a1
        moveq #2,d0
        bsr NgPose
        tst.l d0
        bpl Echec
        moveq #1,d0
        bsr NgPose
        tst.l d0
        bne Echec
        cmp.w #3,d1
        bne Echec
        cmp.w #13,d2
        bne Echec
        cmp.w #7,d3
        bne Echec
        cmp.w #8,d4
        bne Echec
        cmp.w #1,d5
        bne Echec
        cmp.w #16,d6
        bne Echec
        lea Banque,a0
        adda.l 20(a0),a0
        cmpa.l a0,a1
        bne Echec
        lea PageA,a0
        lea PageB,a1
        lea Fond,a2
        move.w #7999,d0
    Remplit
        move.l #-1,(a0)+
        move.l #-1,(a1)+
        move.l #\$12345678,(a2)+
        dbra d0,Remplit
        lea ListeA,a2
        Trace -320,5,16,10
        Trace 320,5,16,10
        Trace 0,200,1,1
        Trace 1,1,0,1
        tst.w (a2)
        bne Echec
        Trace -7,-1,24,3
        Trace 319,199,32,8
        cmp.w #2,(a2)
        bne Echec
        lea ListeB,a2
        Trace 18,3,20,3
        lea ListeA,a2
        lea PageA,a0
        lea Fond,a1
    Partiel
        bsr NgRestaureTraces
    FinPartiel
        tst.w (a2)
        bne Echec
        cmp.l #\$12345678,(a0)
        bne Echec
        cmp.l #\$12345678,172(a0)
        bne Echec
        cmp.l #-1,16(a0)
        bne Echec
        cmp.l #-1,320(a0)
        bne Echec
        cmp.l #-1,31988(a0)
        bne Echec
        cmp.l #\$12345678,31996(a0)
        bne Echec
        lea PageB,a0
        cmp.l #-1,(a0)
        bne Echec
        lea ListeB,a2
        cmp.w #1,(a2)
        bne Echec
        bsr NgRestaureTraces
        cmp.l #\$12345678,488(a0)
        bne Echec
        cmp.l #-1,480(a0)
        bne Echec
        Trace 32,0,16,1
        Trace 5,0,16,1
        cmp.w #1,(a2)
        bne Echec
        cmp.w #3,4(a2)
        bne Echec
        Trace 10,1,16,1
        Trace 20,3,32,8
        cmp.w #-1,(a2)
        bne Echec
        ; Un motif distinct par long révèle une inversion dans MOVEM
        ; ou une erreur de déplacement entre deux blocs de 128 octets.
        movea.l a1,a3
        move.w #7999,d0
    Motif
        move.w d0,(a3)+
        move.w #\$a55a,(a3)+
        dbra d0,Motif
        moveq #51,d5
        moveq #62,d6
        moveq #73,d7
        movea.l a2,a6
    Plein
        bsr NgRestaureTraces
    FinPlein
        cmpa.l #PageB,a0
        bne Echec
        cmpa.l #Fond,a1
        bne Echec
        cmpa.l #ListeB,a2
        bne Echec
        cmpa.l a2,a6
        bne Echec
        cmp.l #51,d5
        bne Echec
        cmp.l #62,d6
        bne Echec
        cmp.l #73,d7
        bne Echec
        tst.w (a2)
        bne Echec
        move.w #7999,d0
    Compare
        cmpm.l (a0)+,(a1)+
        bne Echec
        dbra d0,Compare
        ; Vérifier tous les points d'entrée de la copie, sur deux
        ; lignes. La dernière colonne aboutit au bout de la page.
        lea PageB,a0
        lea Fond,a1
        lea 31680(a1),a3
        moveq #79,d0
    Uniforme
        move.l #\$12345678,(a3)+
        dbra d0,Uniforme
        moveq #1,d7
    Largeur
        lea 31680(a0),a3
        moveq #79,d0
    Efface
        clr.l (a3)+
        dbra d0,Efface
        move.w #1,(a2)
        move.w #31680,2(a2)
        move.w d7,4(a2)
        move.w #2,6(a2)
        bsr NgRestaureTraces
        lea 31680(a0),a3
        moveq #1,d0
    Ligne
        moveq #0,d1
    Groupe
        moveq #0,d2
        cmp.w d7,d1
        bhs.s Verifie
        move.l #\$12345678,d2
    Verifie
        cmp.l (a3)+,d2
        bne Echec
        cmp.l (a3)+,d2
        bne Echec
        addq.w #1,d1
        cmp.w #20,d1
        blo.s Groupe
        dbra d0,Ligne
        addq.w #1,d7
        cmp.w #20,d7
        bls.s Largeur
        tst.l Garde
        bne Echec
        tst.l Limite
        bne Echec
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    Banque incbin "#{w}/bank.nga"
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    ListeA ds.b NG_TRACE_BYTES
    ListeB ds.b NG_TRACE_BYTES
    Limite ds.l 1
    PageA ds.b 32000
    PageB ds.b 32000
    Garde ds.l 1
    Fond ds.b 32000
  ASM
  probe(w,%w[Partiel FinPartiel Plein FinPlein]) do |m,times|
    puts "#{m} animation and independent pages OK, cycles partial/full #{times['FinPartiel'][0]-times['Partiel'][0]}/#{times['FinPlein'][0]-times['Plein'][0]}"
  end
end
