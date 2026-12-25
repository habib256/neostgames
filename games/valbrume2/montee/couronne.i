; Six genres, seize crans, dix lignes de 224 pixels. Les six genres
; partagent les mêmes angles et le même éclairage. Voir pilier.i.
PrepareDalles
    lea Nez,a0
    lea NezTons,a1
    lea NezAngles,a2
    lea Dalles,a3
    bra Projette

    section data
Nez       incbin "out/nez.bin"
NezTons   incbin "out/nez_tons.bin"
NezAngles incbin "out/nez_angles.bin"
    even
    section text
