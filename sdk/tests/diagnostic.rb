require_relative 'probe'

Dir.mktmpdir do |w|
  prg,listing = %w[TEST.PRG sym].map{|name|File.join(w,name)}
  File.write(prg,'program')
  File.write(listing,'symbols')
  build = NgDiagnostic.identity(prg,listing)
  reports = [0x10000,0x51000].map do |base|
    d = NgDiagnostic.new({'Parent'=>16},128,build)
    raise if d.report('st','early',0,nil)[:checkpoint]
    feed = ->(off,op){d.instruction('cyc=1 %08X: %s'%[base+off,op],base+off,base)}
    feed.call(2,'bsr.w')
    d.interrupt
    feed.call(64,'rte')
    feed.call(16,'jsr')
    9.times{|i|feed.call(32+i*2,'nop')}
    d.stop('Echec',23,{seed:42,tick:7})
    feed.call(54,'rts')
    r = d.report('st','exit',45,nil)
    raise unless r[:pc_offsets]==(34..48).step(2).to_a && r[:text_base]==base
    raise unless r[:stack].map{|e|e[:symbol]}==%w[Parent text+0x20] && !r[:stack_partial]
    raise unless r[:checkpoint]=={seed:42,tick:7} && r[:frame]==23
    r.except(:text_base)
  end
  raise unless reports.uniq.size==1
  NgDiagnostic.check!(reports.first,prg,listing)
  [listing,prg].each do |file|
    original = File.read(file)
    File.write(file,original+'!')
    begin
      NgDiagnostic.check!(reports.first,prg,listing)
      raise 'Stale input accepted'
    rescue RuntimeError => e
      raise unless e.message.include?('listing mismatch')
    ensure
      File.write(file,original)
    end
  end
end
puts 'Diagnostic: relocation, interrupted call, checkpoint and build identity OK'
exit unless ARGV.include?('--video')

Dir.mktmpdir do |w|
  File.write("#{w}/test.s",<<~'ASM')
    NG_SYSTEME equ 1
    NG_PAL equ 1
        section text
        include "include/asm/neost.i"
        include "asm/ste/detect.i"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        moveq #119,d7
    .wait
        stop #$2300
        dbra d7,.wait
        move.w #$2700,sr
        move.l sp,a5
        move.l #$feedbeef,d6
    Tick
        nop
    Checkpoint
        bsr NgEstSTE
        tst.b d0
        beq Succes
        bsr Parent
    Succes
        nop
    Echec
        move.l a5,sp
        NgSortiePAL
    Retour
        rts
    Parent
        bsr Child
        rts
    Child
        bra Echec
    Vertical
        rte
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
  ASM
  old = ENV['NG_FAILURE_DIR']
  ENV['NG_FAILURE_DIR'] = "#{w}/failures"
  begin
    probe(w,%w[Tick Checkpoint],replay:{start:'Tick',finish:'Checkpoint',seed:'D6',state:{}}) do |machine,*|
      raise unless machine=='st'
    end
    raise 'Missed STE failure'
  rescue RuntimeError => e
    raise unless e.message.start_with?('Render failed: ste Echec')
  ensure
    ENV['NG_FAILURE_DIR'] = old
  end
  dirs = Dir["#{w}/failures/*"]
  raise unless dirs.size==1
  dir = dirs.first
  r = JSON.parse(File.read("#{dir}/failure.json"),symbolize_names:true)
  NgDiagnostic.check!(r,"#{dir}/TEST.PRG","#{dir}/sym")
  raise r.inspect unless r[:stack].map{|s|s[:symbol]}==%w[Parent Child] &&
    r[:checkpoint].values_at(:seed,:tick)==[0xfeedbeef,0]
  puts 'Diagnostic: ST success and STE failure archive OK'
end
