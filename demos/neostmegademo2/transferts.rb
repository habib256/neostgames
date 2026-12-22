# Mesurer les deux géométries, lancement et attente compris. Le second
# tampon doit rester identique au premier, marges de chaque ligne incluses.
require 'tmpdir'
require_relative '../../sdk/tests/probe'
source=File.expand_path('transferts.i',__dir__)
Dir.chdir(File.expand_path('../../sdk',__dir__))
Dir.mktmpdir do |w|
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_RESTORE equ 1
    NG_BLITTER equ 1
        section text
        include "include/asm/neost.i"
        include "#{source}"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        lea Source,a0
        move.w #7999,d0
    Remplit
        move.w d0,(a0)+
        move.w #42330,(a0)+
        dbra d0,Remplit
        move.w #120,d7
    Attend
        stop #8960
        dbra d7,Attend
        move.w #9984,sr
        lea Source,a0
        lea CompactCPU,a1
    Bille
        bsr SauveCPU
    FinBille
        lea Source,a0
        lea CompactAuto,a1
    AutoBille
        bsr SauveBille
    FinAutoBille
        lea PageCPU,a0
        lea CompactCPU,a1
    Retrait
        bsr RemetCPU
    FinRetrait
        lea PageAuto,a0
        lea CompactAuto,a1
    AutoRetrait
        bsr RemetBille
    FinAutoRetrait
        bsr Compare
        lea Logiciel,a2
        moveq #0,d7
    Plan
        bsr PlansCPU
    FinPlan
        lea Materiel,a2
        moveq #0,d7
    AutoPlan
        bsr TransfertPlans
    FinAutoPlan
        bsr Compare
        NgSortiePAL
    Succes
    Retour
        rts
    Vertical
        rte
    Compare
        lea PageCPU,a0
        lea PageAuto,a1
        move.w #639,d0
    Mot
        cmpm.l (a0)+,(a1)+
        bne.s Echec
        dbra d0,Mot
        rts
    Echec
        bra.s Echec
    Logiciel dc.l Source,PageCPU
    Materiel dc.l Source,PageAuto
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    EtatExtensions ds.b NG_RESTORE_BYTES
    EtatBlitter ds.b NG_BLITTER_BYTES
    Source ds.b 32000
    CompactCPU ds.b 256
    CompactAuto ds.b 256
    PageCPU ds.b 2560
    PageAuto ds.b 2560
  ASM
  labels=%w[Bille FinBille AutoBille FinAutoBille Retrait FinRetrait AutoRetrait FinAutoRetrait Plan FinPlan AutoPlan FinAutoPlan BlocBille CopieBlitter]
  probe(w,labels,180) do |m,t|
    raise "#{m}: hardware path" unless [t['BlocBille'].size,t['CopieBlitter'].size]==(m=='ste' ? [2,1] : [0,0])
    %w[Bille Retrait Plan].each do |nom|
      cpu,auto=['','Auto'].map{|prefix| t['Fin'+prefix+nom].fetch(0)-t[prefix+nom].fetch(0)}
      puts "#{m} #{nom} CPU=#{cpu} auto=#{auto} cycles"
    end
  end
end
