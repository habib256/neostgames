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
	ruby tests/ui.rb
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

.PHONY: ngtool test-ngtool test-sparse
ngtool:
	cmake -S tools/ngtool -B out/ngtool -DCMAKE_BUILD_TYPE=Release
	cmake --build out/ngtool --config Release
	cmake --install out/ngtool --config Release --prefix out

test-ngtool: ngtool
	ruby tests/ngtool.rb
	ruby tests/assets.rb
	ruby tests/bank.rb
	ruby tests/motion.rb

test-sparse: test-ngtool
	ruby tests/sparse.rb

.PHONY: test-traces bench-anim
test-traces: test-ngtool
	ruby tests/traces.rb

bench-anim: ngtool
	out/bin/ngtool budget "$(ANIM)"
	ruby benchmarks/anim.rb "$(ANIM)"

.PHONY: preview test-scenes
preview:
	ruby examples/preview/build.rb "$(ANIM)" "$(PAL)" "$(SEQ)" "$(BOXES)"

test-scenes: test-ngtool
	ruby tests/scenes.rb
	ruby tests/preview.rb
	ruby tests/editor.rb

.PHONY: test-motion
test-motion: ngtool
	ruby tests/motion.rb --video

.PHONY: bench-traces
bench-traces: ngtool
	ruby benchmarks/traces.rb

.PHONY: bench-ym
bench-ym: ngtool
	ruby benchmarks/ym.rb

.PHONY: ui test-ui
ui:
	ruby examples/ui/build.rb

test-ui: ui
	ruby tests/ui.rb --video
	ruby tests/coast.rb
