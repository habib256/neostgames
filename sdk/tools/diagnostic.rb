require 'json'
require 'zlib'
require 'fileutils'
require 'tmpdir'
require_relative 'trace_flow'

class NgDiagnostic
  include NgTraceFlow
  def self.identity(prg,listing)
    {prg_crc32:'%08x'%Zlib.crc32(File.binread(prg)),
     listing_crc32:'%08x'%Zlib.crc32(File.binread(listing))}
  end

  def self.check!(report,prg,listing)
    actual = identity(prg,listing)
    raise 'PRG or VASM listing mismatch' unless report.fetch(:build)==actual
  end

  def initialize(symbols,length,build)
    @names = symbols.invert
    @length = length
    @build = build
    @stack = []
    @pcs = []
    @truncated = false
  end

  def interrupt
    @irq = true
  end

  def instruction(line,pc,base)
    return if @stopped || !base
    offset = pc-base
    return unless offset.between?(0,@length-1)
    if @base && @base!=base
      @stack.clear
      @pcs.clear
      @previous = nil
    end
    @base = base
    @pcs.shift if @pcs.size==8
    @pcs << offset
    # Une sonde peut démarrer au milieu d'une routine. Conserver alors
    # la partie connue de la trace sans déduire d'appel antérieur.
    if @irq || @previous
      begin
        trace_edge(offset,nil)
      rescue RuntimeError
        @stack.clear
        @truncated = true
      end
    end
    @previous = line[/:\s+((?:bsr|jsr|rts|rte)\b)/i,1]&.downcase
  end

  def stop(label,frame,sample)
    return if @stopped
    @stopped = label
    @frame = frame
    @sample = sample
  end

  def report(machine,reason,frame,sample)
    {machine:machine,reason:@stopped=='Echec' ? 'Echec' : reason,build:@build,
     frame:@frame || frame,checkpoint:@stopped ? @sample : sample,
     text_base:@base,pc_offsets:@pcs.dup,stack_partial:@truncated,
     stack:@stack.map{|e|e.slice(:kind,:offset,:symbol)}}
  end

  def save(w,report)
    dest = File.expand_path(ENV.fetch('NG_FAILURE_DIR','out/failures'))
    FileUtils.mkdir_p(dest)
    dir = Dir.mktmpdir("probe-#{report[:machine]}-",dest)
    FileUtils.cp("#{w}/c/TEST.PRG",dir)
    FileUtils.cp("#{w}/sym",dir)
    self.class.check!(report,"#{dir}/TEST.PRG","#{dir}/sym")
    File.write("#{dir}/failure.json",JSON.pretty_generate(report)+"\n")
    dir
  end

  private
  def push(offset,_,kind)
    if @stack.size==64
      @stack.shift
      @truncated = true
    end
    @stack << {kind:kind,offset:offset,symbol:@names.fetch(offset){'text+0x%x'%offset},prior:@previous}
  end

  def pop(_)
    @previous = @stack.pop[:prior]
  end
end

if $PROGRAM_NAME==__FILE__
  abort 'Usage: ruby tools/diagnostic.rb FAILURE_DIRECTORY' unless ARGV.size==1
  dir = ARGV.first
  report = JSON.parse(File.read("#{dir}/failure.json"),symbolize_names:true)
  NgDiagnostic.check!(report,"#{dir}/TEST.PRG","#{dir}/sym")
  puts JSON.pretty_generate(report)
end
