# Adaptation des points d'entrée au même contrat A0/A1/D0/D1.
Dir.chdir(ENV.fetch('PACK68_HOME'))
def assemble(name,source)
  File.write("#{name}.s",source)
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-nosym','-o',"#{name}.bin","#{name}.s",exception:true)
end

%w[normal fastest smallest].each do |variant|
  assemble("lz4-#{variant}",File.read("lz4-68k/lz4_#{variant}.asm").gsub("repeat","rept").delete("{").gsub("}","endr"))
end
# Brancher sur les routines autonomes de la version figée du bootstrap Atari.
header=File.read('L-Packer/src/bootstrap_data_gen.h')
{'zx0'=>[222,0x8c,0x8c], 'deflate'=>[1056,0x8e,0x3e0]}.each do |name,(size,base,entry)|
  body=header[/bootstrap_#{name}_atari_noflash_notext.*?\{([^}]+)/m,1]
  bytes=body.scan(/0x../).map(&:hex).pack('C*')
  raise name unless bytes.size==size && bytes[base-2,2]=="\x4e\x75".b
  branch=entry==base ? ''.b : [0x6000,entry-base+2].pack('nn')
  File.binwrite("#{name}.bin",branch+bytes[base..])
end
asm=File.binread('gup/ni_pack/atari_st/arj_m7f.s')
assemble('arj7'," exg a0,a1\n"+asm.sub(/^export decode_m7/,''))
# Garder le décodeur seul, sans le déménagement et la relocation TOS.
asm=File.binread('STrinkler/src/bootstrap/normal.asm').delete("\r")
asm=asm[asm.index(/^INIT_ONE_PROB/)..asm.index(/^mEnd:/)-1]
asm.sub!('ShrinklerDecompress:'," move.l a0,a4\n move.l a1,a5")
asm.sub!(/^\s*IF NUM_CONTEXTS=.*?^\.init:/m,"\n move.l #NUM_CONTEXTS,d6\n.init:")
asm.sub!(/^\s*lea.l\s+\(NUM_CONTEXTS.*?^GetKind:/m,"\n lea NUM_CONTEXTS*2(a7),a7\n rts\nGetKind:")
assemble('strinkler',asm)
