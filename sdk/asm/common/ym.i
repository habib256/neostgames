; NgYm11 masque : A0 pointe sur les registres YM 0 à 10. Les bits 6 et 7
; du registre R7 sont nuls dans les données. Le paramètre désigne
; l’octet contenant uniquement les directions des ports, sauvegardées au départ.
; Détruit D0.B, A1, CCR et avance A0 de 11. À sérialiser avec les autres accès.
NgYm11 macro
    lea $ffff8800.w,a1
ngYmReg set 0
    rept 11
    move.b #ngYmReg,(a1)
    move.b (a0)+,d0
    ifeq ngYmReg-7
    or.b \1,d0
    endc
    move.b d0,2(a1)
ngYmReg set ngYmReg+1
    endr
    endm

; NgSauveMix registre,ports : mémoriser R7 et ses deux bits de direction.
NgSauveMix macro
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,d0
    move.b d0,\1
    and.b #$c0,d0
    move.b d0,\2
    endm

; Nécessite YmMuet de systeme.i. Restaurer R7 avant de rendre le système.
NgRendMix macro
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b \1,$ffff8802.w
    endm
