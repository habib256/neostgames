# Le SDK se construit aussi après copie hors de NeoSTGames.
VASM ?= vasmm68k_mot
export VASM
.PHONY: all c test test-video test-disk bench inputs test-inputs
all: inputs
	sh examples/scroll/build.sh
c:
	AVEC_C=1 sh examples/scroll/build.sh
test: all
	ruby tests/modules.rb
test-video: test-inputs
	sh tests/scroll.sh
bench:
	ruby benchmarks/pack.rb
test-disk:
	sh tests/disque.sh
inputs:
	mkdir -p examples/entrees/out
	"$(VASM)" -m68000 -Ftos -no-opt -nosym -o examples/entrees/out/PAD.PRG examples/entrees/pad.s
test-inputs: inputs
	ruby tests/entrees.rb
