require_relative '../tools/profile'
require_relative '../tools/profile_diff'

# L'interruption survient juste avant la première instruction d'un appel.
# La pile contient alors une adresse de retour et le cadre d'exception.
def synthetic(base)
  profiler = NgProfile.new({'Tick'=>0,'Checkpoint'=>4,'Parent'=>8,'Child'=>16,'Timer'=>24})
  [[0,0,'jsr',0],[10,8,'bsr.w',4],[20,24,'nop',14],[24,26,'rte',14],
   [44,16,'nop',8],[50,18,'rts',8],[66,12,'rts',4],[82,4,'nop',0]].each do |cycle,pc,op,depth|
    profiler.interrupt if pc==24
    absolute = base+pc
    profiler.instruction("cyc=#{cycle} %08X: %s A7=%08X"%[absolute,op,4096-depth],absolute-base)
  end
  raise 'Wrong stack peak' unless profiler.stack_peak==14
  profiler.report([{tick:0,frame:7,seed:0}],budget:80)
end

a = synthetic(0x10200)
raise 'Relocation mismatch' unless a==synthetic(0x24000)
raise 'Wrong parent' unless a['Parent'].values_at(:self_cycles,:children_cycles,:irq_cycles)==[26,22,24]
raise 'Wrong root' unless a['Tick'].values_at(:self_cycles,:children_cycles,:irq_cycles,:overruns)==[10,48,24,1]
raise 'Wrong interrupt' unless a['Timer'][:self_cycles]==24 && a['Child'][:self_cycles]==22
puts 'Profile: nested calls, interrupted branch, cycle attribution and relocation OK'

# Le différentiel doit conserver le sens après - avant et refuser un
# changement de scénario, même si les coûts restent identiques.
before = {'st'=>{'prg_bytes'=>20,'peak_bytes'=>100,'packed_bytes'=>10,'stack_peak_bytes'=>4,
  'timer_b'=>{'max_delta'=>11},'routines'=>JSON.parse(JSON.generate(a)),
  'steps'=>[{'seed'=>0,'pass'=>0,'step'=>0,'state'=>[0,0,1,2]}]}}
after = JSON.parse(JSON.generate(before))
after['st']['packed_bytes'] -= 2
after['st']['routines']['Child']['max_cycles'] += 3
after['st']['routines'].delete('Timer')
diff = profile_diff(before,after).fetch('st')
raise 'Incorrect profile delta' unless diff['packed_bytes']==-2 &&
  diff.dig('routines','Child','max_cycles')==3 && diff.dig('routines','Timer','status')=='removed'
after['st']['steps'][0]['state'][-1] += 1
begin
  profile_diff(before,after)
  raise 'Divergent replay accepted'
rescue RuntimeError => e
  raise unless e.message=='Replay mismatch on st'
end
puts 'Profile comparison: signed changes, removed routines and replay divergence OK'
