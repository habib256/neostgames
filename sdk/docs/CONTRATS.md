# Contrats du 68000

Les tampons et les écrans sont fournis par le programme. Aligner les mots et les longs sur des adresses paires.

- **Depart** appelle Demarre en superviseur puis termine le programme via GEMDOS. Définir EtatSysteme sur 64 octets. Appeler SauveSysteme avant toute modification des vecteurs, puis RendSysteme en sortie. Sauvegarder séparément les registres supplémentaires utilisés par le programme.
- **Silhouette** reçoit en a0 le début de la ligne écran, en a1 les seize variantes, en d0.w l'abscisse modulo 512, en d1.w la largeur en groupes de seize avec débordement et en d2.w la hauteur positive. Limiter les sprites à la fenêtre de découpe prévue, x de −112 à 319. Le programme contrôle la hauteur et le bas d'écran. Prévoir dix octets par groupe et par ligne par phase, masque de transparence puis quatre plans. Registres de travail d0 à d5, d7, a0 et a1.
- **NgCopie160** utilise quatre MOVEM de dix registres par ligne. Adresses source et destination en a1 et a0, supplément de pas source signé en a6.w, nombre de lignes moins un en d7.w. Zones distinctes. Aucun tampon. Registres détruits en tête du module.
- **DecompacteSur** reçoit a0 et d0.l pour la source et sa longueur, a1 et a4 pour la destination et sa fin exclusive. d0.l vaut zéro en cas de succès et −1 en cas d'erreur. Le contenu partiel doit alors être abandonné. La variante Decompacte est réservée aux flux internes validés à la construction. Le compresseur hôte vérifie systématiquement le retour aux octets originaux.
- **Toile** emploie des indices de 0 à 15 et une valeur négative pour les pixels transparents. Choisir une largeur multiple de seize. La méthode decalages ajoute un groupe et génère les seize phases de gauche à droite.

Les coûts du rendu dépendent du nombre de blocs masqués et des lectures vidéo. Relever les cycles dans le programme consommateur avec son écran et ses interruptions actifs.
