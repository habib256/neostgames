# Chaque projet possède son dossier out. Les tests longs réassemblent le jeu.
.NOTPARALLEL:
VASM ?= $(if $(wildcard tools/bin/vasmm68k_mot),$(CURDIR)/tools/bin/vasmm68k_mot,vasmm68k_mot)
NEOST_ROOT ?= $(abspath ../neost)
export VASM NEOST_ROOT
D1 = demos/neostmegademo
D2 = demos/neostmegademo2
V = games/valbrume
E = games/etincelle
.PHONY: all sdk c demos games megademo belier megademo2 scrolling etincelle valbrume prototypes run-valbrume run-etincelle test-sdk test-valbrume test-etincelle test-demos test test-long test-changed check bench release
all: sdk demos games
sdk:
	$(MAKE) -C sdk all
c:
	$(MAKE) -C sdk c
demos: megademo belier megademo2 scrolling
games: valbrume etincelle
megademo:
	sh $(D1)/build.sh
belier:
	sh $(D1)-belier/build.sh
megademo2:
	sh $(D2)/build.sh
scrolling:
	sh $(D2)/scrolling/build.sh
valbrume:
	sh $(V)/raid/build.sh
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
	$(MAKE) -C sdk test test-video
test-valbrume: valbrume
	ruby $(V)/raid/manette.rb
test-etincelle: etincelle
	sh $(E)/test.sh
test-demos: demos
	sh $(D1)/verifie-image.sh
	ruby tools/disks.rb demos
test: test-sdk test-valbrume test-etincelle test-demos
test-long: test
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
release: all
	ruby tools/disks.rb release
