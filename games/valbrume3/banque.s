; Données dépliées au démarrage. Assemblées à l'adresse zéro, puis comprimées
; par banque.rb, qui transmet chaque étiquette au programme.
    org 0
Bram incbin "out/bram.bin"
    include "out/motifs.i"
    include "out/bandeaux.i"
    ; Même dépliage que les sprites. Ces tables ne contiennent aucune
    ; adresse à reloger et ne sont lues qu'après la remise en ordre.
    even
Normales incbin "out/normales.bin"
Bords incbin "out/bords.bin"
Pistes incbin "out/pistes.bin"
Lumieres incbin "out/lumieres.bin"
Barre incbin "out/barre.bin"
Entete incbin "out/entete.bin"
ChoixFin incbin "out/actions.bin"
Chiffres incbin "out/chiffres.bin"
Arcs incbin "out/arcs.bin"
Air incbin "out/air.bin"
    even
Coeurs incbin "out/coeurs.bin"
Flammes incbin "out/flammes.bin"
Police incbin "out/police.bin"
    end
