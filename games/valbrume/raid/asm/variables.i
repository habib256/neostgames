SuiteArches ds.b 16*46*64-(FinBlason-Arches)
HautIntact ds.b 1
CheminPret ds.b 1
SourceCourse ds.l 1
; Le mot haut décrit les 16 phases du plan médian, le bas celles de
; l'avant-plan. Les trois banques de défilement restent à taille fixe.
MilieuxManquants ds.w 1
PhasesManquantes ds.w 1
LigneCourse ds.w 1
PhaseCourse ds.w 1
DerniereCamera ds.w 1
ReculCamera ds.w 1
; Arches (bits 0..15), maisons (17..23) et berges (25..31).
PontManquant ds.l 1
CourseActive equ Arches+16*2048
; La bande médiane composée est indépendante des phases des deux masques.
CacheCrete equ CourseActive+14*160
CleCrete equ CacheCrete+6*160
MilieuA equ Village+5120
MilieuB equ Berges+3328
    ifgt MilieuA+10*3072-Village-36864
    fail "Middle cache overlaps skyline"
    endc
    ifgt MilieuB+6*3072-Berges-26624
    fail "Middle cache overlaps backdrop"
    endc
PhaseMilieu ds.b 4*6
; Le pont et les frises ne sont jamais visibles ensemble.
CacheFrises equ Arches+4*2944
CacheMilieu equ Arches+7*2944
CacheAvant equ CacheMilieu+42*160
CacheChemin equ Arches+16*2944-16*512
    ifd CONTINENT
    ifgt FinCarteVisite-FlotVisite
    fail "Demo overlaps scrolling water"
    endc
    ifgt ToitsVisite+NG_PAIRS_BYTES-DallesPont
    fail "Pixel table overlaps saved floor"
    endc
    ifgt RiveVisite+3328-Arches-47104
    fail "Demo overlaps end of bridge"
    endc
    ifgt DallesPont+1088-PontBrut
    fail "Demo overlaps span"
    endc
    endc
    ifgt CacheAvant+24*160-CacheChemin
    fail "Demo cache overflow"
    endc
    ifgt CleCrete+2-CacheChemin
    fail "Bridge cache overflow"
    endc
DecorCache ds.w 1
CleMilieu ds.w 1
CleAvant ds.w 1
CielDemo ds.w 4
PositionToits ds.w 4
TexteDemo ds.w 4
LectureProfil ds.b 76
Vues ds.l 4
    ifd CONTINENT
Quartier ds.w 1
ObjetPort ds.w 1
ObstacleX ds.w 1
AgeObjet ds.w 1
RestePiste ds.w 1
NbPieges ds.w 1
Pieges ds.l 24
; Jusqu’à 24 empreintes de deux octets par page. Page vaut 0,2,4,6.
NbAttaches ds.w 4
Attaches ds.b 4*64
ProchainObjet ds.l 1
EquipePort ds.l 1
    endc
Paysage ds.w 1
Ciels ds.w 4
DelaiDemo ds.w 1
SeuilDemo ds.w 1
PlanDemo ds.w 1
; Plan dont le ciel est à l'écran : il suit le rideau, pas le compte.
PlanEncres ds.w 1
EffetDemo ds.w 1
PagePubliee ds.l 1
PageRideau ds.l 1
    ifd CONTINENT
; Ordre des pavés des rideaux du jeu, hors de la visite.
OrdreCourant ds.l 1
OrdreJeu ds.w 500
    endc
    ifnd CONTINENT
OrdreRideau ds.w 500
    endc
IndexRideau ds.w 1
Traversee ds.w 1
FilmMer ds.w 1
PagesMer ds.w 1
CleRade ds.w 1
VoilePrete ds.w 1
VoileSuivante ds.w 1
VoileVisible ds.w 1
ChoixAvant ds.b 1
PauseAvant ds.b 1
PauseRecit ds.w 1
PageRecit ds.w 1
EtatRecit ds.w 1
Suspendu ds.w 1
HauteurEcu ds.w 1
DirectionEcu ds.w 1
    ifd CONTINENT
ArriereRecent ds.w 1
ArriereReserve ds.w 1
ReversPossible ds.w 1
RiposteArc ds.w 1
    endc
PierreUse ds.w 1
CycleRaid ds.w 1
TourSurvie ds.w 1
Assauts ds.b 1
Feintes ds.b 1
TempsVague ds.w 1
TotalVagues ds.w 1
InfoPage ds.w 4
PluiePage ds.w 4*20
LigneDefi ds.b 16
Scores ds.w 4
Coeurs ds.w 1
Vague ds.w 1
Secteur ds.w 1
ChocX ds.w 1
ChocY ds.w 1
CameraChoc ds.w 1
DureeChoc ds.w 1
TeinteChoc ds.w 1
Bilan ds.w 1
Protection ds.w 1
VieCible ds.w 1
Repit ds.w 1
Bande ds.b 2*TailleG
Eclaireur ds.b TailleG
Archer ds.b TailleG
FlecheX ds.w 1
FlecheY ds.w 1
SensFleche ds.w 1
ChuteFleche ds.w 1
TirsArcher ds.w 1
CleArcher ds.w 1
    ifd CONTINENT
; Les deux tireurs occupent la même fiche et ne peuvent pas lancer
; deux projectiles simultanés. La mèche vit indépendamment de la fiche.
Artificier ds.w 1
TirsBombe ds.w 1
RouleBombe ds.w 1
MecheBombe ds.w 1
SouffleBombe ds.w 1
AgeBombe ds.w 1
BombeX ds.w 1
BombeY ds.w 1
DepartBombe ds.w 1
CibleBombe ds.w 1
RenvoiBombe ds.w 1
Fuites ds.w 1
PertesVues ds.b 4
DernierTemoin ds.l 1
FinPoudre
    ifne (FinPoudre-Artificier)&3
    fail "Incomplete patrol reset"
    endc
    include "out/cachearc.i"
; Le tireur ne joue jamais pendant la visite à trois pages. Il reprend
; les anciennes marges du ciel dans la vallée, puis le bourrage avant
; la voile dans la banque des marins. Ne pas toucher aux 128 lignes.
TailleArc equ GroupesArc*14+2
CacheArc equ Berges+26624+128*160
CacheArcPort equ Voilier-TailleArc
    ifgt TailleArc-6144
    fail "Archer cache overlaps bridge"
    endc
; Les deux vues occupent au plus 30 720 octets sur la quatrième page.
OrdreRideau equ Escales+30720
    endc
RepitParade ds.w 1
AvanceRaid ds.w 1
Passage ds.l 1
    ifd CONTINENT
PasDroite ds.w 1
    endc
; Les deux banques échangent leur contenu au passage de niveau.
RoiArt equ BanqueRaid
Adresses equ RoiArt
Pleins equ RoiArt+480
RoiTemps ds.w 1
RoiPas ds.w 1
RoiPhase ds.w 1
RoiFurie ds.w 1
RoiVie ds.w 1
RoiPause ds.w 1
RoiChoc ds.w 1
Couronne ds.w 1
SignalVbl ds.w 1
HorlogeJeu ds.w 1
VueFond ds.l 1
Zones ds.b 4*32
DerniereCle ds.l 1
    include "out/cachepose.i"
TaillePose equ GroupesPose*14+2
CachePose ds.b TaillePose
    ifd CONTINENT
AutreCle ds.l 1
DernierCache ds.w 1
AutrePose ds.b TaillePose
; Pendant le film du phare Bram garde le premier cache. Les gros
; plans disposent du second pour doubler les pixels des six visages.
TableDouble equ AutrePose
    iflt TaillePose-512
    fail "Face expansion table exceeds spare pose"
    endc
    endc
    ifd EXTRA
SilhouetteTest ds.b TailleG
    endc
OndeRoi ds.w 1
Envol ds.w 1
ChuteRoi ds.w 1
PalierGardien ds.w 1
ProchaineTranche ds.w 1
Bruit ds.w 1
SonActif ds.w 1
SonPas ds.w 1
    ifd CONTINENT
ScoreComplet ds.w 1
    else
Record ds.w 1
    endc
Points ds.w 1
Serie ds.w 1
DureeSerie ds.w 1
Ruban ds.w 1
DelaiRuban ds.w 1
Foudre ds.w 1
Abscisse ds.w 1
TemoinBas ds.b 1
Contre ds.b 1
Integrite ds.w 1
ScoreDuel ds.w 1
BasTitre ds.w 1
Intro ds.w 1
Rideau ds.w 4
AncienScore ds.w 4
AncienRuban ds.w 4
AnciensArcs ds.w 4
ConseilVu ds.w 4
FrontFeu ds.w 1
TirMine ds.w 1
PasTir ds.w 1
AgeTir ds.w 1
GenreTir ds.w 1
TracesTir ds.w 4
; État du duel de Valbrume, remis à zéro à chaque entrée en arène.
RoiStyle ds.w 1
GardeFer ds.w 1
RoiSuite ds.w 1
RoiChoix ds.w 1
RoiRetard ds.w 1
RoiHache ds.w 1
; Lecture musicale dans la VBL. Mesure est le déplacement dans une voix.
Arrangement ds.w 1
SousPas ds.w 1
MotifsSon ds.l 3
TrameSon ds.b 12
AppelMusical ds.w 1
ReponseMusicale ds.w 1
NoteReponse ds.w 1
