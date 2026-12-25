; Données dépliées au démarrage. Assemblées à l'adresse zéro, puis comprimées
; par banque.rb, qui transmet chaque étiquette au programme.
    org 0
Foret incbin "out/foret.bin"
Glacier incbin "out/glacier.bin"
Royaume incbin "out/royaume.bin"
Grotte incbin "out/grotte.bin"
Bram incbin "out/bram.bin"
    include "out/motifs.i"
    include "out/bandeaux.i"
    end
