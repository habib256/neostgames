require 'open3'

# Le premier tour des deux bancs parcourt les décalages dans l'ordre de la
# banque. Lire les masques réels avant l'émulation, sans toucher au chronométrage.
class PhaseReport
  def initialize(path,frame)
    tool = File.expand_path('../out/bin/ngtool',__dir__)
    csv,status = Open3.capture2(tool,'phases',path,'--frame',frame.to_s)
    raise 'Invalid sprite phases' unless status.success?
    @rows = csv.lines(chomp:true)
    @header = @rows.shift
  end

  def print_cycles(machine,cycles)
    raise 'Incomplete phase timings' unless cycles.values.all?{|values|values.size==@rows.size}
    puts "machine,#{@header},#{cycles.keys.join(',')}"
    @rows.each_with_index do |row,i|
      puts [machine,row,*cycles.values.map{|values|values[i]}].join(',')
    end
  end
end
