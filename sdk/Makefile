# Le SDK se construit aussi après copie hors de NeoSTGames.
VASM ?= vasmm68k_mot
export VASM
.PHONY: all c test test-video bench
all:
	sh examples/scroll/build.sh
c:
	AVEC_C=1 sh examples/scroll/build.sh
test: all
	ruby tests/modules.rb
test-video:
	sh tests/scroll.sh
bench:
	ruby benchmarks/pack.rb
