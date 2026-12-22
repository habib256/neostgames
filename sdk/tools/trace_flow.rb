# La trace décrit les instructions avant exécution. Une interruption
# suspend donc l'effet du dernier appel jusqu'à la reprise après RTE.
module NgTraceFlow
  def trace_edge(offset,cycle)
    if @irq
      push(offset,cycle,:irq)
      @irq = false
    else
      while @previous=='rte'
        raise 'Unexpected RTE' unless @stack.last&.fetch(:kind)==:irq
        pop(cycle)
      end
      case @previous
      when 'bsr','jsr'
        push(offset,cycle,:call)
      when 'rts'
        raise 'Unexpected RTS' unless @stack.last&.fetch(:kind)==:call
        pop(cycle)
      end
    end
  end
end
