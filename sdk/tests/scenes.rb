require_relative 'ngfixture'
require_relative 'probe'
require 'json'

Dir.mktmpdir do |w|
  Dir.mkdir("#{w}/c")
  File.binwrite("#{w}/a","ABC")
  File.binwrite("#{w}/b","WXYZ")
  system(NGTOOL,'bank',"ONE=#{w}/a","TWO=#{w}/b",'-o',"#{w}/c/TEST.NGB",exception:true)
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_BANK equ 1
    NG_REPLAY equ 1
        section text
        lea Chemin,a0
        lea Zone,a1
        moveq #67,d0
        bsr NgChargeBanque
        tst.l d0
        bpl Depart
        tst.l Zone
        bne Depart
        lea Chemin,a0
        lea Zone,a1
        moveq #68,d0
        bsr NgChargeBanque
        move.l d0,Resultat
        include "include/asm/neost.i"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        move.w #119,d7
    Attend
        stop #\$2300
        dbra d7,Attend
        move.w #\$2700,sr
    Charge
        cmp.l #68,Resultat
        bne Echec
        lea Zone,a0
        moveq #68,d0
        moveq #1,d1
        bsr NgRessource
        tst.l d0
        bne Echec
        cmp.l #4,d1
        bne Echec
        cmp.l #\$5758595a,(a1)
        bne Echec
    Invalide
        moveq #67,d0
        moveq #0,d1
        bsr NgRessource
        tst.l d0
        bpl Echec
        move.l #-1,56(a0)
        moveq #68,d0
        moveq #0,d1
        bsr NgRessource
        tst.l d0
        bpl Echec
        tst.l Garde
        bne Echec
    Note
        lea Flux,a0
        moveq #24,d0
        move.l #\$feedbeef,d1
        moveq #50,d2
        bsr NgReplayInit
        cmp.l #12,d0
        bne Echec
        lea Pas,a3
        moveq #4,d7
    Enregistre
        move.b (a3)+,d1
        move.b (a3)+,d2
        moveq #24,d0
        bsr NgReplayNote
        dbra d7,Enregistre
        cmp.l #24,d0
        bne Echec
        moveq #9,d1
        bsr NgReplayNote
        tst.l d0
        bpl Echec
        tst.l Limite
        bne Echec
    Relit
        lea Curseur,a2
        moveq #23,d0
        bsr NgReplayOuvre
        tst.l d0
        bpl Echec
        moveq #24,d0
        bsr NgReplayOuvre
        tst.l d0
        bne Echec
        cmp.l #\$feedbeef,d1
        bne Echec
        cmp.w #50,d2
        bne Echec
        move.l d1,d6
        moveq #0,d5
        lea Attendu,a3
        moveq #4,d7
    Verifie
        stop #\$2300
        move.w #\$2700,sr
    Tick
        bsr NgReplayLit
        tst.l d0
        beq Echec
        cmp.b (a3)+,d1
        bne Echec
        cmp.b (a3)+,d2
        bne Echec
        cmp.b (a3)+,d3
        bne Echec
        ; État logique minimal du rejeu : déplacement et impulsion de tir.
        btst #3,d1
        beq.s .fire
        addq.l #2,d5
    .fire
        tst.b d2
        bpl.s Checkpoint
        add.l #256,d5
    Checkpoint
        dbra d7,Verifie
        bsr NgReplayLit
        tst.l d0
        bne Echec
        lea Flux,a0
        clr.w 12(a0)
        moveq #24,d0
        bsr NgReplayOuvre
        tst.l d0
        bpl Echec
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
    Chemin dc.b "TEST.NGB",0
    Pas dc.b 8,0,8,0,8,0,0,128,0,0
    Attendu dc.b 8,8,0,8,0,0,8,0,0,0,128,136,0,0,0
        even
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    Resultat ds.l 1
    Zone ds.b 68
    Garde ds.l 1
    Flux ds.b 24
    Limite ds.l 1
    Curseur ds.b NG_REPLAY_BYTES
  ASM
  replay = {start:'Tick',finish:'Checkpoint',seed:'D6',state:{'D1'=>255,'D2'=>255,'D3'=>255,'D5'=>0xffffffff}}
  results = []
  probe(w,%w[Charge Invalide Note Relit Verifie Tick Checkpoint],replay:replay) do |m,times,samples|
    raise 'Unexpected replay length' unless times['Verifie'].size==5 && samples.size==5
    raise 'Wrong replay seed' unless samples.all?{|s|s[:seed]==0xfeedbeef}
    raise 'Skipped frame' unless samples.each_cons(2).all?{|a,b| b[:frame]==a[:frame]+1}
    raise 'Unexpected replay state' unless samples.map{|s|s[:state].last}==[2,4,6,262,262]
    results << samples
    puts "#{m} GEMDOS, bounds and replay OK, max tick=#{samples.map{|s|s[:cycles]}.max} cycles, timer IRQ delay=#{samples.first[:timer_irq_max_cycles]} cycles"
  end
  results.first.zip(results.last).each do |st,ste|
    raise "Replay mismatch at tick #{st[:tick]}" unless st.values_at(:seed,:tick,:state)==ste.values_at(:seed,:tick,:state)
  end
  File.write(ENV['REPLAY_REPORT'],JSON.pretty_generate(results.flatten)+"\n") if ENV['REPLAY_REPORT']
end
