# Chaque projet possède son dossier out. Les tests longs réassemblent le jeu.
.NOTPARALLEL:
VASM ?= $(if $(wildcard tools/bin/vasmm68k_mot),$(CURDIR)/tools/bin/vasmm68k_mot,vasmm68k_mot)
NEOST_ROOT ?= $(abspath ../neost)
export VASM NEOST_ROOT
D1 = demos/neostmegademo
D2 = demos/neostmegademo2
V = games/valbrume
V2 = games/valbrume2
.PHONY: valbrume-ii run-valbrume-ii test-valbrume-ii
V3 = games/valbrume3
.PHONY: valbrume-iii run-valbrume-iii test-valbrume-iii
E = games/etincelle
.PHONY: all sdk c demos games megademo belier megademo2 scrolling etincelle valbrume prototypes run-valbrume run-etincelle test-sdk test-valbrume test-etincelle test-demos test test-long test-changed check bench release snapshot
.PHONY: forge run-forge test-forge bake-forge kaykit run-kaykit hybrid run-hybrid hybrid-disk
.PHONY: update-valbrume valbrume-i run-valbrume-i test-valbrume-i animations run-animations test-animations import-animations
.PHONY: vibe run-vibe test-vibe test-valbrume-disk test-selection help
all: sdk demos games
help:
	@printf '%s\n' \
	  'Play      make play-valbrume (released disk, no build)' \
	  'Run       make run-valbrume-i | run-valbrume-ii | run-valbrume-iii | run-valbrume | run-etincelle | run-vibe' \
	  'Forge     make run-forge | test-forge | bake-forge | run-kaykit | run-hybrid | hybrid-disk' \
	  'Studio    make animations | run-animations | test-animations' \
	  'Games     make games | valbrume | valbrume-i | valbrume-ii | valbrume-iii | update-valbrume | etincelle | prototypes' \
	  'Demos     make demos | megademo | belier | megademo2 | scrolling | vibe' \
	  'SDK       make sdk | c | test-sdk | bench | bench-poses | bench-boot' \
	  'Check     make check (rebuild and compare with releases/ and local out/ references)' \
	  'Tests     make test | test-long | test-changed | test-court | test-valbrume-i | test-valbrume-ii | test-valbrume-iii | test-valbrume-story | test-valbrume | test-valbrume-disk | test-etincelle | test-vibe | test-demos' \
	  'Package   make release (finished productions to releases/) | snapshot (development disks to out/tests/)'
vibe:
	sh demos/vibedemo/build.sh
run-vibe: vibe
	sh tools/run.sh demos/vibedemo/out/VibeDemo.st
test-vibe: vibe
	python3 demos/vibedemo/test.py
sdk:
	$(MAKE) -C sdk all
c:
	$(MAKE) -C sdk c
demos: megademo belier megademo2 scrolling vibe
games: valbrume valbrume-ii etincelle
megademo:
	sh $(D1)/build.sh
belier:
	sh $(D1)-belier/build.sh
megademo2: scrolling vibe etincelle
	sh $(D2)/build.sh --ready
scrolling:
	sh $(D2)/scrolling/build.sh
hybrid: animations
	node $(V)/animations/kaykit/build.js --hybrid
	node $(V)/animations/test.js $(V)/out/hybrid-edits.json
	ruby $(V)/animations/apply.rb $(V)/out/hybrid-edits.json
run-hybrid: hybrid
	@if command -v open >/dev/null; then open $(V)/out/Hybrid.html; else xdg-open $(V)/out/Hybrid.html; fi
hybrid-disk: hybrid
	sh $(V)/animations/hybrid/disk.sh
kaykit: animations
	node $(V)/animations/kaykit/build.js
	node $(V)/animations/test.js $(V)/out/kaykit-edits.json
	ruby $(V)/animations/apply.rb $(V)/out/kaykit-edits.json
run-kaykit: kaykit
	@if command -v open >/dev/null; then open $(V)/out/KayKit.html; else xdg-open $(V)/out/KayKit.html; fi
forge:
	node $(V)/animations/forge/build.js
run-forge: forge
	@if command -v open >/dev/null; then open $(V)/out/Forge.html; else xdg-open $(V)/out/Forge.html; fi
test-forge: forge
	node $(V)/animations/forge/test.js
bake-forge: test-forge animations
	node $(V)/animations/forge/bake.js "$(RIG)"
	node $(V)/animations/test.js $(V)/out/forge-edits.json
	ruby $(V)/animations/apply.rb $(V)/out/forge-edits.json
animations:
	ruby $(V)/animations/build.rb
test-animations: animations
	node $(V)/animations/test.js
import-animations: animations
	@test -n "$(EDITS)" || { echo 'Set EDITS to the exported project path'; exit 1; }
	node $(V)/animations/test.js "$(EDITS)"
	ruby $(V)/animations/apply.rb "$(EDITS)"
	ruby -rfileutils -e 'FileUtils.cp(ARGV[0],ARGV[1]) unless File.identical?(*ARGV)' -- "$(EDITS)" $(V)/animations/edits.json
run-animations: animations
	@if command -v open >/dev/null; then open $(V)/out/Animations.html; else xdg-open $(V)/out/Animations.html; fi
valbrume:
	sh $(V)/raid/build.sh
valbrume-ii:
	sh $(V2)/build.sh
run-valbrume-ii: valbrume-ii
	sh tools/run.sh $(V2)/out/Beyond.st
test-valbrume-ii: valbrume-ii
	printf '%s\n' mer pilote tardif gestes terre | xargs -P 3 -I{} env PARTIES={} ruby $(V2)/test.rb
	set -e; for t in contre rang mecanismes vagues retour impact reaction musique scarabee enigmes passage; do ruby $(V2)/test_$$t.rb; done
	$(MAKE) test-montee
# La montée seule, pour les essais. Elle finit aussi le jeu.
.PHONY: montee run-montee test-montee
montee:
	sh $(V2)/montee/build.sh
run-montee: montee
	sh tools/run.sh $(V2)/montee/out/Montee.st
test-montee: montee
	ruby $(V2)/montee/test.rb
# Prototype : hors de games, de test et des disquettes publiées pour l'instant.
valbrume-iii:
	sh $(V3)/build.sh
run-valbrume-iii: valbrume-iii
	sh tools/run.sh $(V3)/out/Descent.st
test-valbrume-iii: valbrume-iii
	ruby $(V3)/test.rb
valbrume-i:
	VALBRUME_I=1 sh $(V)/raid/build.sh
# Le jeu démarre depuis AUTO, comme sur la disquette : le bureau GEM lui
# prendrait la mémoire dont il a besoin.
run-valbrume-i: valbrume-i
	sh tools/run.sh $(V)/out/Continent.st
# Jouer la disquette publiée, sans rien construire.
.PHONY: play-valbrume
play-valbrume:
	sh tools/run.sh releases/Valbrume.st
.PHONY: test-valbrume-story
test-valbrume-story: valbrume-i
	PROFILE_ONLY=1 ruby $(V)/raid/aventure.rb
	ruby $(V)/raid/raccord.rb
	ruby $(V)/raid/choix.rb
	ruby $(V)/raid/merites.rb
	MACHINE=st ruby $(V)/raid/traversee_test.rb $(V)/out/Continent.st
	MACHINE=ste ruby $(V)/raid/traversee_test.rb $(V)/out/Continent.st
test-valbrume-i: valbrume-i
	ruby $(V)/raid/frises.rb
	ruby $(V)/raid/transport.rb
	ruby $(V)/raid/manette.rb
	ruby $(V)/raid/clavier.rb
	ruby $(V)/raid/arene.rb
	ruby $(V)/raid/deux.rb
	ruby $(V)/raid/objets.rb
	ruby $(V)/raid/rythme.rb
	ruby $(V)/raid/raccord.rb
	ruby $(V)/raid/phare.rb
	ruby $(V)/raid/choix.rb
	ruby $(V)/raid/merites.rb
	ruby $(V)/raid/breches.rb
	ruby $(V)/raid/patrouilles.rb
	ruby $(V)/raid/maitrise.rb
	ruby $(V)/raid/gestes_test.rb
	ruby $(V)/raid/artificier.rb
	ruby $(V)/raid/aventure.rb
	ruby $(V)/raid/traversee_test.rb
	VALBRUME_I=1 ruby $(V)/raid/disquette.rb
	VALBRUME_I=1 ruby $(V)/raid/voyage.rb
	MACHINE=st ruby $(V)/raid/traversee_test.rb $(V)/out/Continent.st
	MACHINE=ste ruby $(V)/raid/traversee_test.rb $(V)/out/Continent.st
.PHONY: test-court
# Suite courte pour le travail courant, sur ST seulement : budget mémoire
# (dans la construction), arène, objets, patrouilles et disquette. La
# suite longue reste requise avant une candidate ou un envoi sur main.
test-court: valbrume-i
	MACHINES=st ruby $(V)/raid/arene.rb
	MACHINES=st ruby $(V)/raid/objets.rb
	MACHINES=st ruby $(V)/raid/patrouilles.rb
	VALBRUME_I=1 ruby $(V)/raid/disquette.rb
etincelle:
	sh $(E)/build.sh
prototypes:
	sh $(V)/mouvements/build.sh
	sh $(V)/salle/build.sh
	sh $(V)/traversee/build.sh
run-valbrume:
	sh $(V)/raid/dev.sh
run-etincelle: etincelle
	sh tools/run.sh $(E)/out/Etincelle.st
test-sdk:
	$(MAKE) -C sdk test test-disk test-video
# Les retouches locales priment. Ne remplacer la disquette de test
# qu'après la validation des banques et le parcours des trois actes.
update-valbrume: hybrid-disk migration prototypes test-valbrume test-valbrume-disk test-valbrume-ii
	CAMPAGNE=1 ruby $(V)/raid/epreuve.rb
	mkdir -p out/tests
	cp $(V)/out/Raid.st out/tests/.Valbrume.st.tmp
	mv out/tests/.Valbrume.st.tmp out/tests/Valbrume.st
	cp $(V2)/out/Beyond.st out/tests/.Valbrume-II.st.tmp
	mv out/tests/.Valbrume-II.st.tmp out/tests/Valbrume-II.st
test-valbrume-disk: valbrume
	ruby $(V)/raid/disquette.rb
	ruby $(V)/raid/voyage.rb
test-valbrume: valbrume
	ruby $(V)/animations/hybrid/check.rb
	ruby $(V)/raid/manette.rb
	ruby $(V)/raid/record.rb
	ruby $(V)/raid/serments.rb
test-etincelle: etincelle
	sh $(E)/test.sh
test-demos: demos test-vibe
	sh $(D2)/verify-menu.sh
	sh $(D1)/verifie-image.sh
	ruby tools/disks.rb demos
test-selection:
	ruby tools/test_changed.rb
test: test-selection test-sdk test-valbrume test-valbrume-ii test-etincelle test-demos
test-long: test test-valbrume-disk
	MESURE=1 sh $(V)/raid/verify.sh
	CAMPAGNE=1 ruby $(V)/raid/epreuve.rb
	sh $(D1)/sortie.sh
test-changed:
	ruby tools/changed.rb
bench: valbrume
	$(MAKE) -C sdk bench
	SHORT=1 SCENES=1 EXTRA=0 FRAMES=20 ruby $(V)/raid/banc.rb
check: all
	ruby tools/disks.rb check
release: megademo valbrume-i
	ruby tools/disks.rb release
snapshot: all
	ruby tools/disks.rb snapshot

.PHONY: migration
migration: animations
	node $(V)/animations/hybrid/migration.js

.PHONY: bench-poses
bench-poses: etincelle
	sh $(D2)/givre/build.sh
	ruby tools/pose_profiles.rb

.PHONY: bench-boot
bench-boot: etincelle montee valbrume-iii
	ruby sdk/benchmarks/boot.rb $(E)/out/Etincelle.st $(E)/out/SPARK.PRG $(E)/out/spark.lst Vbl
	ruby sdk/benchmarks/boot.rb $(V2)/montee/out/Montee.st $(V2)/montee/out/CLIMB.PRG $(V2)/montee/out/montee.lst Vertical
	ruby sdk/benchmarks/boot.rb $(V3)/out/Descent.st $(V3)/out/SNOW.PRG $(V3)/out/glisse.lst Vbl Banque=$(V3)/out/banque.bin
