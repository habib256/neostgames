NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_DMA equ 1
NG_BLITTER equ 1
NG_ASSET equ 1
NG_ASSET_LOG equ 1
NG_ASSET_STATS equ 1
    include "ids.i"
    section text
    ; Charger A et la banque commune avant la prise de contrôle du MFP.
    lea CommonFile,a0
    lea CommonData,a1
    lea Shared,a2
    lea NgTable_COMMON,a3
    move.l #NG_BANK_SIZE_COMMON,d0
    bsr NgAssetLoad
    tst.l d0
    bmi Depart
    move.l d3,SharedGen
    lea StateA,a2
    lea NgTable_A,a3
    lea FileA,a0
    lea DataA,a1
    move.l #NG_BANK_SIZE_A,d0
    bsr NgAssetLoad
    tst.l d0
    bmi Depart
    move.l d3,Old
    lea StateB,a2
    lea NgTable_B,a3
    lea FileB,a0
    lea DataB,a1
    move.l #NG_BANK_SIZE_B-1,d0
    bsr NgAssetLoad
    tst.l d0
    bpl Depart
    tst.l DataB
    bne Depart
    lea Truncated,a0
    lea DataB,a1
    move.l #NG_BANK_SIZE_B,d0
    bsr NgAssetLoad
    tst.l d0
    bpl Depart
    tst.l StateB
    bne Depart
    lea Corrupt,a0
    lea DataB,a1
    move.l #NG_BANK_SIZE_B,d0
    bsr NgAssetLoad
    tst.l d0
    bpl Depart
    tst.l StateB
    bne Depart
    lea FileB,a0
    lea DataB,a1
    move.l #NG_BANK_SIZE_B,d0
    bsr NgAssetLoad
    tst.l d0
    bmi Depart
    move.l d3,New
    st Loaded
    include "include/asm/neost.i"

Find macro
    move.l #NG_ID_\1,d0
    move.l #NG_TYPE_\1,d1
    moveq #\2,d2
    bsr NgAssetGet
    endm
Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    move.w #119,d7
.wait
    stop #$2300
    dbra d7,.wait
    move.w #$2700,sr
    tst.b Loaded
    beq Echec
    lea Shared,a2
    move.l SharedGen,d3
    Find COLORS,1
    tst.l d0
    bne Echec
    cmp.l #32,d1
    bne Echec
    move.l a1,PalettePtr
    Find RARE,2
    tst.l d0
    bpl Echec
    lea StateA,a2
    move.l Old,d3
    move.l #NG_ID_HALL,d0
    move.l #NG_TYPE_COLORS,d1
    moveq #1,d2
    bsr NgAssetGet
    tst.l d0
    bpl Echec
    Find SHOP,2
    tst.l d0
    bpl Echec
    Find HALL,1
    tst.l d0
    bne Echec
    cmp.l #$4e475031,(a1)
    bne Echec
    ; Annuler la bascule pendant le son sur STE. A reste valide.
    movea.l a1,a0
    move.l d1,d0
    bsr NgDmaPlay
    tst.l d0
    bmi Echec
    beq.s Switch
    move.l Old,d3
    bsr NgAssetRelease
    tst.l d0
    bpl Echec
    Find HALL,1
    tst.l d0
    bne Echec
    bsr NgDmaStop
Switch
    move.l Old,d3
    bsr NgAssetRelease
    tst.l d0
    bne Echec
    ; Une altération de contenu laisse le répertoire valide.
    not.b DataA+36
    lea DataA,a0
    lea NgTable_A,a3
    move.l #NG_BANK_SIZE_A,d0
    bsr NgAssetOpen
    tst.l d0
    bpl Echec
    tst.l StateA
    bne Echec
    not.b DataA+36
    lea StateB,a2
    move.l New,d3
    Find SHOP,2
    tst.l d0
    bne Echec
    cmp.l #$73686f70,(a1)
    bne Echec
    lea Shared,a2
    move.l SharedGen,d3
    Find COLORS,2
    tst.l d0
    bne Echec
    cmpa.l PalettePtr,a1
    bne Echec
    lea StateA,a2
    lea DataA,a0
    lea NgTable_A,a3
    move.l #NG_BANK_SIZE_A,d0
Open
    bsr NgAssetOpen
Opened
    tst.l d0
    bne Echec
    move.l d3,Again
    move.l Old,d3
    Find HALL,1
    tst.l d0
    bpl Echec
    move.l Again,d3
Fast
    Find HALL,1
Found
    tst.l d0
    bne Echec
    lea StateB,a2
    move.l New,d3
    bsr NgAssetRelease
    tst.l d0
    bne Echec
    lea Shared,a2
    move.l SharedGen,d3
    Find COLORS,4
    tst.l d0
    bne Echec
    cmpa.l PalettePtr,a1
    bne Echec
    move.l Guard,d0
    or.l GuardA,d0
    or.l GuardB,d0
    or.l GuardC,d0
    bne Echec
    movem.l NgAssetUses,d0-d5
    move.l NgAssetPeak,d6
    move.l NgAssetLive,d7
Logged
    nop
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte
    section data
    NgAssetTables
NgAssetUses dc.l NG_ASSET_TAG
    ds.b NG_ASSET_LOG_BYTES-4
CommonFile dc.b "COMMON.NGB",0
FileA dc.b "A.NGB",0
FileB dc.b "B.NGB",0
Corrupt dc.b "CRC.NGB",0
Truncated dc.b "BAD.NGB",0
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
NgAssetLive ds.l 1
NgAssetPeak ds.l 1
Shared ds.b NG_ASSET_BYTES
StateA ds.b NG_ASSET_BYTES
StateB ds.b NG_ASSET_BYTES
SharedGen ds.l 1
Old ds.l 1
New ds.l 1
Again ds.l 1
PalettePtr ds.l 1
Guard ds.l 1
CommonData ds.b NG_BANK_SIZE_COMMON
GuardA ds.l 1
DataA ds.b NG_BANK_SIZE_A
GuardB ds.l 1
DataB ds.b NG_BANK_SIZE_B
GuardC ds.l 1
Loaded ds.b 1
