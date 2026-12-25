; Données dépliées au démarrage. Assemblées à l'adresse zéro, puis comprimées
; par banque.rb, qui transmet chaque étiquette au programme.
    org 0
Bram incbin "out/bram.bin"
    include "out/motifs.i"
    include "out/bandeaux.i"
    end
