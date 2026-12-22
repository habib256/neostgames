require 'json'

# Seules les mesures d'une même suite de pas et d'entrées sont comparables.
def profile_diff(before,after)
  raise 'Machine mismatch' unless before.keys.sort==after.keys.sort
  before.to_h do |name,old|
    new_run = after.fetch(name)
    checkpoints = lambda do |run|
      run.fetch('steps').map{|s|s.values_at('seed','pass','step')+[s.fetch('state').last(2)]}
    end
    raise "Replay mismatch on #{name}" unless checkpoints.call(old)==checkpoints.call(new_run)
    delta = ->(a,b,fields){fields.to_h{|k|[k,b.fetch(k)-a.fetch(k)]}}
    summary = delta.call(old,new_run,%w[peak_bytes packed_bytes stack_peak_bytes prg_bytes])
    summary['timer_b_cycles'] = new_run.fetch('timer_b').fetch('max_delta')-old.fetch('timer_b').fetch('max_delta')
    a,b = [old,new_run].map{|r|r.fetch('routines')}
    summary['routines'] = (a.keys|b.keys).sort.to_h do |key|
      fields = %w[calls self_cycles children_cycles irq_cycles median_cycles max_cycles overruns]
      diff = if a[key] && b[key]
               delta.call(a[key],b[key],fields)
             else
               {'status'=>a[key] ? 'removed' : 'added'}
             end
      [key,diff]
    end
    [name,summary]
  end
end

if $PROGRAM_NAME==__FILE__
  abort 'Usage: ruby tools/profile_diff.rb BEFORE.json AFTER.json' unless ARGV.size==2
  puts JSON.pretty_generate(profile_diff(*ARGV.map{|path|JSON.parse(File.read(path))}))
end
