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
	ruby tests/prg.rb
	ruby tests/headless.rb
	ruby tests/build_cache.rb
	ruby tests/raid_fast.rb --host
	ruby tests/dense.rb
	ruby tests/optimal.rb
	ruby tests/select.rb
	ruby tests/selected_bank.rb
	ruby tests/storage.rb
	ruby tests/diagnostic.rb
	ruby tests/ui.rb
test-video: test-inputs test-restore
	ruby tests/raid_fast.rb
	ruby tests/dense_tos.rb
	ruby tests/dense_safe.rb
	ruby tests/select.rb --video
	ruby tests/selected_bank.rb --video
	ruby tests/storage.rb --video
	sh tests/scroll.sh
bench:
	ruby benchmarks/pack.rb
.PHONY: bench-banks
bench-banks:
	ruby benchmarks/banks.rb $(BANKS)
test-disk:
	sh tests/disque.sh
inputs:
	mkdir -p examples/entrees/out
	"$(VASM)" -m68000 -Ftos -no-opt -nosym -o examples/entrees/out/PAD.PRG examples/entrees/pad.s
test-inputs: inputs
	ruby tests/input.rb
	ruby tests/entrees.rb
	ruby tests/ikbd.rb
	ruby tests/sortie.rb

.PHONY: ngtool test-ngtool test-sparse test-atlas test-clip
ngtool:
	cmake -S tools/ngtool -B out/ngtool -DCMAKE_BUILD_TYPE=Release
	cmake --build out/ngtool --config Release
	cmake --install out/ngtool --config Release --prefix out

test-ngtool: ngtool
	ruby tests/compat.rb
	ruby tests/ngtool.rb
	ruby tests/assets.rb
	ruby tests/columns.rb
	ruby tests/strips.rb
	ruby tests/atlas.rb
	ruby tests/bank.rb
	ruby tests/verify_bank.rb
	ruby tests/manifest.rb
	ruby tests/motion.rb
	ruby tests/sample.rb

test-atlas: ngtool
	ruby tests/atlas.rb --studio

test-sparse: test-ngtool
	ruby tests/sparse.rb

test-clip: ngtool
	ruby tests/clip.rb

.PHONY: test-traces bench-anim
test-traces: test-ngtool
	ruby tests/traces.rb

bench-anim: ngtool
	out/bin/ngtool budget "$(ANIM)"
	ruby benchmarks/anim.rb "$(ANIM)"

.PHONY: atlas preview test-scenes
atlas: ngtool
	ruby tools/atlas.rb "$(ANIM)" "$(PAL)" "$(FRAME)"

preview:
	ruby examples/preview/build.rb "$(ANIM)" "$(PAL)" "$(SEQ)" "$(BOXES)"

test-scenes: test-diagnostic test-ngtool test-assets test-cutscene test-menu test-save test-clip test-sparse
	ruby tests/scenes.rb
	ruby tests/preview.rb
	ruby tests/editor.rb

.PHONY: test-motion
test-motion: ngtool
	ruby tests/motion.rb --video

.PHONY: bench-traces bench-blitter
bench-blitter:
	ruby benchmarks/blitter.rb

bench-traces: ngtool bench-blitter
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

.PHONY: test-restore
test-restore:
	ruby tests/restore.rb

.PHONY: test-dma
test-dma: ngtool test-mix test-impacts bench-pan bench-mix-rates
	ruby benchmarks/dma_margin.rb
	ruby tests/sample.rb
	ruby tests/dma.rb

.PHONY: test-mix
test-mix: ngtool
	ruby tests/mix.rb

.PHONY: test-impacts
test-impacts: ngtool
	ruby tests/impacts.rb

.PHONY: bench-pan
bench-pan:
	ruby benchmarks/pan.rb

.PHONY: bench-mix-rates
bench-mix-rates: ngtool
	ruby benchmarks/mix_rates.rb

.PHONY: test-assets
test-assets: ngtool
	ruby tests/assets_scene.rb

.PHONY: test-cutscene
test-cutscene: ngtool
	ruby tests/cutscene.rb
	COAST_SCRIPT=1 ruby tests/coast.rb

.PHONY: menu test-menu test-save
menu: ngtool
	COAST_MENU=1 UI_OUT=out/menu ruby examples/ui/build.rb

test-menu: ngtool
	ruby tests/menu.rb
	ruby tests/menu_video.rb

test-save: ngtool
	ruby tests/save.rb

.PHONY: bench-profile
bench-profile:
	ruby tests/profile.rb
	ruby benchmarks/profile.rb

.PHONY: test-compiled bench-compiled
test-compiled: ngtool
	ruby tests/compiled.rb

ifeq ($(PHASES),1)
bench-compiled: ngtool
endif
bench-compiled:
	ruby benchmarks/compiled.rb "$(ANIM)"

.PHONY: verify-host verify-sdk package
verify-host:
	ruby distribution/verify.rb --host
verify-sdk:
	ruby distribution/verify.rb
package:
	sh distribution/build.sh
	ruby distribution/package.rb

.PHONY: test-diagnostic
test-diagnostic:
	ruby tests/diagnostic.rb --video
