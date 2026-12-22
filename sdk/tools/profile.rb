require_relative 'trace_flow'

# Une fenêtre par pas logique. Les adresses sont déjà relatives au segment
# texte, grâce au vecteur VBL et au listing VASM utilisés par la sonde.
class NgProfile
  include NgTraceFlow
  attr_reader :stack_peak
  def initialize(symbols,start:'Tick',finish:'Checkpoint')
    @start = symbols.fetch(start)
    @finish = symbols.fetch(finish)
    @names = symbols.invert
    @stack = []
    @calls = Hash.new{|h,k|h[k]=[]}
    @tick = @stack_peak = 0
  end

  def interrupt
    @irq = true unless @stack.empty?
  end

  def instruction(line,offset)
    return if @stack.empty? && offset!=@start
    cycle = line[/\Acyc=(\d+)/,1].to_i
    sp = Integer(line[/\bA7=(\h+)/,1],16)
    if @stack.empty?
      @sp = sp
      push(offset,cycle,:root)
    else
      trace_edge(offset,cycle)
    end
    @stack_peak = [@stack_peak,@sp-sp].max
    if offset==@finish
      raise 'Unbalanced call stack' unless @stack.size==1
      pop(cycle)
      @tick += 1
    end
    @previous = line[/:\s+(\w+)/,1]&.downcase
  end

  def report(samples,budget:160256)
    raise 'Incomplete profile' unless @stack.empty? && @tick==samples.size && @tick>0
    @calls.sort.to_h.transform_values do |calls|
      durations = calls.map{|r|r[:elapsed]}.sort
      n = calls.size
      worst = calls.max_by{|r|r[:elapsed]}
      sample = samples.fetch(worst[:tick])
      {calls:n,self_cycles:calls.sum{|r|r[:self]},children_cycles:calls.sum{|r|r[:children]},
       irq_cycles:calls.sum{|r|r[:irq]},median_cycles:(durations[(n-1)/2]+durations[n/2])/2.0,
       max_cycles:durations.last,overruns:durations.count{|v|v>budget},
       worst:sample.slice(:tick,:frame,:seed,:pass,:step)}
    end
  end

  private
  def push(offset,cycle,kind)
    @stack << {name:@names.fetch(offset){'text+0x%x'%offset},start:cycle,kind:kind,
               children:0,irq:0,tick:@tick,prior:@previous}
  end

  def pop(cycle)
    entry = @stack.pop
    @previous = entry[:prior]
    elapsed = cycle-entry[:start]
    own = elapsed-entry[:children]-entry[:irq]
    raise 'Invalid cycle interval' if own<0
    @calls[entry[:name]] << entry.merge(elapsed:elapsed,self:own)
    return if @stack.empty?
    parent = @stack.last
    if entry[:kind]==:irq
      parent[:irq] += elapsed
    else
      parent[:children] += elapsed-entry[:irq]
      parent[:irq] += entry[:irq]
    end
  end
end
